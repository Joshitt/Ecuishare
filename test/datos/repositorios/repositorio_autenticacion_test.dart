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
  _AlmacenFalso({this.renovacion});

  String? acceso;
  String? renovacion;

  @override
  Future<String?> leerAcceso() async => acceso;

  @override
  Future<String?> leerRenovacion() async => renovacion;

  @override
  Future<void> borrar() async {
    acceso = null;
    renovacion = null;
  }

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

  // RF-09: recuperar la sesión al abrir la app.
  test('sin token guardado no hay sesión y no se llama al servidor', () async {
    var llamadas = 0;
    final repo = RepositorioAutenticacionApi(
      ServicioAutenticacion(ClienteApi(cliente: MockClient((_) async {
        llamadas++;
        return http.Response('', 500);
      }))),
      _AlmacenFalso(),
    );

    expect(await repo.recuperarSesion(), isNull);
    expect(llamadas, 0);
  });

  test('con token válido renueva, guarda el par nuevo y devuelve la sesión con el nombre', () async {
    final almacen = _AlmacenFalso(renovacion: '36|renovacion');
    final repo = RepositorioAutenticacionApi(
      ServicioAutenticacion(ClienteApi(cliente: MockClient((peticion) async {
        final autorizacion = peticion.headers['Authorization'];
        if (peticion.url.path.endsWith('/auth/refresh') && autorizacion == 'Bearer 36|renovacion') {
          return http.Response('{"data":{"access_token":"37|nuevo","refresh_token":"38|nuevo"}}', 200);
        }
        if (peticion.url.path.endsWith('/auth/perfil') && autorizacion == 'Bearer 37|nuevo') {
          return http.Response(_perfil, 200);
        }
        return http.Response('', 500);
      }))),
      almacen,
    );

    final sesion = await repo.recuperarSesion();

    expect(sesion?.nombre, 'Usuario');
    expect(almacen.acceso, '37|nuevo');
    expect(almacen.renovacion, '38|nuevo');
  });

  test('el par nuevo queda guardado aunque después falle el perfil', () async {
    final almacen = _AlmacenFalso(renovacion: '36|renovacion');
    final repo = RepositorioAutenticacionApi(
      ServicioAutenticacion(ClienteApi(cliente: MockClient((peticion) async {
        if (peticion.url.path.endsWith('/auth/refresh')) {
          return http.Response('{"data":{"access_token":"37|nuevo","refresh_token":"38|nuevo"}}', 200);
        }
        throw http.ClientException('sin red');
      }))),
      almacen,
    );

    await expectLater(repo.recuperarSesion(), throwsA(isA<http.ClientException>()));
    expect(almacen.renovacion, '38|nuevo');
  });

  group('si el servidor rechaza la renovación se borran los tokens y no hay sesión', () {
    // 401: token vencido, usado o revocado. 403: institución sin servicio activo.
    for (final codigo in [401, 403]) {
      test('HTTP $codigo', () async {
        final almacen = _AlmacenFalso(renovacion: '36|renovacion');
        final repo = RepositorioAutenticacionApi(
          ServicioAutenticacion(ClienteApi(cliente: MockClient((_) async => http.Response(
                '{"error":{"codigo":"NO_AUTENTICADO","mensaje":"x","detalles":{}}}',
                codigo,
              )))),
          almacen,
        );

        expect(await repo.recuperarSesion(), isNull);
        expect(almacen.renovacion, isNull);
      });
    }
  });

  group('sin red o con el servidor caído se conservan los tokens y se avisa del fallo', () {
    final fallos = <String, Future<http.Response> Function()>{
      'sin red': () async => throw http.ClientException('sin red'),
      'HTTP 500': () async => http.Response('{"message":"Server Error"}', 500),
    };

    fallos.forEach((caso, responder) {
      test(caso, () async {
        final almacen = _AlmacenFalso(renovacion: '36|renovacion');
        final repo = RepositorioAutenticacionApi(
          ServicioAutenticacion(ClienteApi(cliente: MockClient((_) => responder()))),
          almacen,
        );

        await expectLater(repo.recuperarSesion(), throwsA(anything));
        expect(almacen.renovacion, '36|renovacion');
      });
    });
  });

  // RF-08: cerrar sesión.
  test('cerrar sesión pide invalidarla con el token de renovación y borra los tokens', () async {
    final enviadas = <http.Request>[];
    final almacen = _AlmacenFalso(renovacion: '36|renovacion')..acceso = '35|acceso';
    final repo = RepositorioAutenticacionApi(
      ServicioAutenticacion(ClienteApi(cliente: MockClient((peticion) async {
        enviadas.add(peticion);
        return http.Response('', 204);
      }))),
      almacen,
    );

    await repo.cerrarSesion();

    expect(enviadas.single.method, 'POST');
    expect(enviadas.single.url.path, endsWith('/auth/logout'));
    expect(enviadas.single.headers['Authorization'], 'Bearer 36|renovacion');
    expect(almacen.acceso, isNull);
    expect(almacen.renovacion, isNull);
  });

  group('aunque el servidor no confirme, cerrar sesión borra los tokens y no da error', () {
    final fallos = <String, Future<http.Response> Function()>{
      'sin red': () async => throw http.ClientException('sin red'),
      'HTTP 500': () async => http.Response('{"message":"Server Error"}', 500),
      'HTTP 401': () async => http.Response('{"message":""}', 401),
    };

    fallos.forEach((caso, responder) {
      test(caso, () async {
        final almacen = _AlmacenFalso(renovacion: '36|renovacion');
        final repo = RepositorioAutenticacionApi(
          ServicioAutenticacion(ClienteApi(cliente: MockClient((_) => responder()))),
          almacen,
        );

        await expectLater(repo.cerrarSesion(), completes);
        expect(almacen.renovacion, isNull);
      });
    });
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
