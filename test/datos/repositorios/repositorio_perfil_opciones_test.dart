import 'dart:convert';

import 'package:app/datos/modelos/contrasena_actual_incorrecta.dart';
import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_perfil.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _AlmacenFalso implements AlmacenTokens {
  @override
  Future<String?> leerAcceso() async => 'acceso-1';

  @override
  Future<String?> leerRenovacion() async => 'renovacion-1';

  @override
  Future<void> borrar() async {}

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {}
}

RepositorioPerfilApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioPerfilApi(ServicioPerfil(api), RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()));
}

http.Response _json(Object cuerpo, [int estado = 200]) =>
    http.Response(jsonEncode(cuerpo), estado, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('guarda el teléfono con PUT y devuelve el perfil actualizado', () async {
    late http.Request pedida;
    final repositorio = _repositorio((peticion) async {
      pedida = peticion;
      return _json({
        'usuario': {'nombre': 'Ana', 'apellidos': 'Ruiz', 'email': 'ana@correo.com', 'telefono': '5512345678'},
      });
    });

    final perfil = await repositorio.guardarTelefono('5512345678');

    expect(pedida.method, 'PUT');
    expect(pedida.url.path, endsWith('/auth/perfil'));
    expect(jsonDecode(pedida.body), {'telefono': '5512345678'});
    expect(perfil.telefono, '5512345678');
  });

  test('cambia la contraseña enviando la actual y la nueva confirmada', () async {
    late http.Request pedida;
    final repositorio = _repositorio((peticion) async {
      pedida = peticion;
      return _json({'mensaje': 'ok'});
    });

    await repositorio.cambiarContrasena(actual: 'vieja-1234', nueva: 'nueva-5678');

    expect(pedida.method, 'POST');
    expect(pedida.url.path, endsWith('/auth/password'));
    expect(jsonDecode(pedida.body), {
      'password_actual': 'vieja-1234',
      'password': 'nueva-5678',
      'password_confirmation': 'nueva-5678',
    });
  });

  test('distingue la contraseña actual equivocada, el límite de intentos y el servidor sin la función', () async {
    Future<void> cambiar(http.Response respuesta) =>
        _repositorio((_) async => respuesta).cambiarContrasena(actual: 'a', nueva: 'b');

    await expectLater(
      cambiar(_json({'errors': {'password_actual': ['no']}}, 422)),
      throwsA(isA<ContrasenaActualIncorrecta>()),
    );
    await expectLater(cambiar(_json({}, 429)), throwsA(isA<DemasiadosIntentos>()));
    await expectLater(cambiar(_json({}, 404)), throwsA(isA<FuncionNoDisponible>()));
  });

  test('convierte la ayuda: preguntas y contactos', () async {
    final repositorio = _repositorio((_) async => _json({
          'preguntas': [
            {'pregunta': '¿Cómo?', 'respuesta': 'Así.'},
          ],
          'contactos': [
            {'nombre': 'Marta Díaz', 'email': 'marta@correo.com'},
          ],
        }));

    final ayuda = await repositorio.ayuda();

    expect(ayuda.preguntas.single.respuesta, 'Así.');
    expect(ayuda.contactos.single.correo, 'marta@correo.com');
  });
}
