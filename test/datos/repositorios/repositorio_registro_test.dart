import 'dart:convert';

import 'package:app/datos/modelos/correo_repetido.dart';
import 'package:app/datos/modelos/datos_registro.dart';
import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/dominio_no_autorizado.dart';
import 'package:app/datos/modelos/institucion_sin_servicio.dart';
import 'package:app/datos/repositorios/repositorio_registro.dart';
import 'package:app/datos/servicios/servicio_registro.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _datos = DatosRegistro(
  nombre: 'Ana',
  apellidos: 'López Ruiz',
  correo: 'ana@alfa.ecuishare-demo.test',
  contrasena: 'abcd1234',
);

RepositorioRegistro _repositorio(Future<http.Response> Function(http.Request) responder) =>
    RepositorioRegistroApi(ServicioRegistro(ClienteApi(cliente: MockClient(responder))));

void main() {
  // RF-56: autorregistro. El área la asigna después el Administrador de Institución.
  test('registrar envía los campos y, sin teléfono, no lo manda', () async {
    late http.Request enviada;
    final repositorio = _repositorio((peticion) async {
      enviada = peticion;
      return http.Response('{"usuario":{"id":9},"mensaje":"x"}', 201);
    });

    await repositorio.registrar(_datos);

    expect(enviada.method, 'POST');
    expect(enviada.url.path, endsWith('/auth/registro'));
    expect(jsonDecode(enviada.body), {
      'nombre': 'Ana',
      'apellidos': 'López Ruiz',
      'email': 'ana@alfa.ecuishare-demo.test',
      'password': 'abcd1234',
      'password_confirmation': 'abcd1234',
    });
  });

  test('con teléfono, lo envía', () async {
    late http.Request enviada;
    final repositorio = _repositorio((peticion) async {
      enviada = peticion;
      return http.Response('{}', 201);
    });

    await repositorio.registrar(const DatosRegistro(
      nombre: 'Ana',
      apellidos: 'López',
      correo: 'ana@alfa.ecuishare-demo.test',
      contrasena: 'abcd1234',
      telefono: '7221234567',
    ));

    expect((jsonDecode(enviada.body) as Map<String, dynamic>)['telefono'], '7221234567');
  });

  // Respuestas reales del backend local (06/12/2026).
  group('dominio rechazado', () {
    const respuestas = {
      'no registrado (404)': (
        404,
        '{"error":{"codigo":"DOMINIO_NO_REGISTRADO","mensaje":"Tu correo no pertenece a una institución registrada","detalles":{}}}'
      ),
      'no autorizado (422)': (
        422,
        '{"error":{"codigo":"VALIDACION","mensaje":"Revisa los campos marcados","detalles":{"dominio":["El dominio no está autorizado."]}}}'
      ),
    };

    respuestas.forEach((caso, respuesta) {
      test(caso, () async {
        // `Response.bytes`: el texto lleva acentos y `Response` asumiría latin1.
        final repositorio = _repositorio((_) async => http.Response.bytes(utf8.encode(respuesta.$2), respuesta.$1));

        await expectLater(repositorio.registrar(_datos), throwsA(isA<DominioNoAutorizado>()));
      });
    });
  });

  // Forma tomada del controlador: no se pudo provocar en local (antes salta el rechazo del dominio).
  test('correo ya registrado (422 en email) es un resultado aparte', () async {
    final repositorio = _repositorio((_) async => http.Response(
          '{"error":{"codigo":"VALIDACION","mensaje":"x","detalles":{"email":["Ya existe una cuenta con ese correo."]}}}',
          422,
        ));

    await expectLater(repositorio.registrar(_datos), throwsA(isA<CorreoRepetido>()));
  });

  test('429 es un resultado aparte', () async {
    final repositorio = _repositorio((_) async => http.Response('{"message":"x"}', 429));

    await expectLater(repositorio.registrar(_datos), throwsA(isA<DemasiadosIntentos>()));
  });

  test('institución sin servicio trae el mensaje del servidor', () async {
    const cuerpo = '{"error":{"codigo":"INSTITUCION_NO_ACTIVA","mensaje":"Tu institución no tiene el servicio activo","detalles":{}}}';
    final repositorio = _repositorio((_) async => http.Response.bytes(
          utf8.encode(cuerpo),
          403,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ));

    await expectLater(
      repositorio.registrar(_datos),
      throwsA(isA<InstitucionSinServicio>()
          .having((e) => e.mensaje, 'mensaje', 'Tu institución no tiene el servicio activo')),
    );
  });

  test('cualquier otra respuesta es un fallo, nunca una cuenta creada', () async {
    final repositorio = _repositorio((_) async => http.Response('{"message":"Server Error"}', 500));

    await expectLater(repositorio.registrar(_datos), throwsA(anything));
  });
}
