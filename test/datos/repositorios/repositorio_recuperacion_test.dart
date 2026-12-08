import 'dart:convert';

import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/repositorios/repositorio_recuperacion.dart';
import 'package:app/datos/servicios/servicio_recuperacion.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

RepositorioRecuperacion _repositorio(Future<http.Response> Function(http.Request) responder) =>
    RepositorioRecuperacionApi(ServicioRecuperacion(ClienteApi(cliente: MockClient(responder))));

RepositorioRecuperacion _respondiendo(int estado) => _repositorio((_) async => http.Response('{"message":"x"}', estado));

const _correo = 'ana@alfa.ecuishare-demo.test';

void main() {
  // RF-05: la app solo pide el enlace; la contraseña nueva se escribe en la web.
  test('pedirEnlace manda el correo y termina bien con 200', () async {
    late http.Request enviada;
    final repositorio = _repositorio((peticion) async {
      enviada = peticion;
      return http.Response('{"mensaje":"x"}', 200);
    });

    await repositorio.pedirEnlace(_correo);

    expect(enviada.method, 'POST');
    expect(enviada.url.path, endsWith('/auth/password/forgot'));
    expect(jsonDecode(enviada.body), {'email': _correo});
  });

  test('429 es un resultado aparte', () async {
    await expectLater(_respondiendo(429).pedirEnlace(_correo), throwsA(isA<DemasiadosIntentos>()));
  });

  for (final estado in [404, 405, 501, 503]) {
    test('$estado significa que la función no está disponible', () async {
      await expectLater(_respondiendo(estado).pedirEnlace(_correo), throwsA(isA<FuncionNoDisponible>()));
    });
  }

  test('cualquier otra respuesta es un fallo, nunca un enlace enviado', () async {
    await expectLater(_respondiendo(500).pedirEnlace(_correo), throwsA(isA<http.ClientException>()));
  });
}
