import 'package:app/datos/modelos/credenciales_incorrectas.dart';
import 'package:app/datos/modelos/cuenta_no_activa.dart';
import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Respuestas reales del backend local (06/12/2026).
const _login = '{"data":{"access_token":"35|acceso","refresh_token":"36|renovacion",'
    '"token_type":"Bearer","usuario":{"id":4,"rol":"usuario_final","institucion_id":1}}}';
const _perfil = '{"usuario":{"usuario_id":4,"nombre":"Usuario","apellidos":"Alfa","telefono":"","nivel":2}}';

class _AlmacenFalso implements AlmacenTokens {
  String? acceso;
  String? renovacion;

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {
    this.acceso = acceso;
    this.renovacion = renovacion;
  }
}

void main() {
  test('iniciar sesión guarda los tokens y devuelve la sesión con el nombre', () async {
    final almacen = _AlmacenFalso();
    final repo = RepositorioAutenticacionApi(
      ServicioAutenticacion(ClienteApi(cliente: MockClient((peticion) async {
        if (peticion.method == 'POST' && peticion.url.path.endsWith('/auth/login')) {
          return http.Response(_login, 200);
        }
        if (peticion.url.path.endsWith('/auth/perfil') && peticion.headers['Authorization'] == 'Bearer 35|acceso') {
          return http.Response(_perfil, 200);
        }
        return http.Response('', 500);
      }))),
      almacen,
    );

    final sesion = await repo.iniciarSesion(correo: 'usuario@alfa.ecuishare-demo.test', contrasena: '12345678');

    expect(sesion.nombre, 'Usuario');
    expect(almacen.acceso, '35|acceso');
    expect(almacen.renovacion, '36|renovacion');
  });

  test('429 es un resultado aparte y trae cuánto esperar según Retry-After', () async {
    final almacen = _AlmacenFalso();
    final repo = RepositorioAutenticacionApi(
      ServicioAutenticacion(ClienteApi(
        cliente: MockClient((_) async => http.Response(
              '{"message":"Demasiadas peticiones. Intenta más tarde."}',
              429,
              headers: {'retry-after': '47'},
            )),
      )),
      almacen,
    );

    await expectLater(
      repo.iniciarSesion(correo: 'usuario@alfa.ecuishare-demo.test', contrasena: 'incorrecta1'),
      throwsA(isA<DemasiadosIntentos>().having((e) => e.espera, 'espera', const Duration(seconds: 47))),
    );
    expect(almacen.acceso, isNull);
  });

  // El servidor solo lo dice con la contraseña correcta (403), así que no revela qué cuentas existen.
  group('cuenta que existe pero todavía no puede entrar', () {
    const mensajes = {
      'CORREO_NO_VERIFICADO': 'Confirma tu correo: abre el enlace que te enviamos. Si no lo encuentras, revisa «Spam».',
      'CUENTA_EN_REVISION':
          'Tu cuenta está en revisión: el administrador de tu institución debe asignarte tu nivel. Te avisaremos cuando esté lista.',
    };

    mensajes.forEach((codigo, mensaje) {
      test(codigo, () async {
        final almacen = _AlmacenFalso();
        final cuerpo = '{"error":{"codigo":"$codigo","mensaje":"$mensaje","detalles":{}}}';
        final repo = RepositorioAutenticacionApi(
          ServicioAutenticacion(ClienteApi(cliente: MockClient((_) async => http.Response(cuerpo, 403)))),
          almacen,
        );

        await expectLater(
          repo.iniciarSesion(correo: 'pendiente@alfa.ecuishare-demo.test', contrasena: '12345678'),
          throwsA(isA<CuentaNoActiva>().having((e) => e.mensaje, 'mensaje', mensaje)),
        );
        expect(almacen.acceso, isNull);
      });
    });
  });

  // RF-04: contraseña errónea, correo inexistente y dominio no registrado dan el mismo resultado.
  group('credenciales incorrectas', () {
    const respuestas = {
      'contraseña errónea o correo inexistente (401)': (
        401,
        '{"error":{"codigo":"NO_AUTENTICADO","mensaje":"Inicia sesión para continuar","detalles":{}}}'
      ),
      'dominio no registrado (404)': (
        404,
        '{"error":{"codigo":"DOMINIO_NO_REGISTRADO","mensaje":"Tu correo no pertenece a una institución registrada","detalles":{}}}'
      ),
    };

    respuestas.forEach((caso, respuesta) {
      test(caso, () async {
        final almacen = _AlmacenFalso();
        final repo = RepositorioAutenticacionApi(
          ServicioAutenticacion(ClienteApi(cliente: MockClient((_) async => http.Response(respuesta.$2, respuesta.$1)))),
          almacen,
        );

        await expectLater(
          repo.iniciarSesion(correo: 'nadie@alfa.ecuishare-demo.test', contrasena: 'incorrecta1'),
          throwsA(isA<CredencialesIncorrectas>()),
        );
        expect(almacen.acceso, isNull);
      });
    });
  });
}
