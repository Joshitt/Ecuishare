import 'dart:convert';

import 'package:app/datos/repositorios/repositorio_avisos.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_avisos.dart';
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

RepositorioAvisosApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioAvisosApi(ServicioAvisos(api), RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()));
}

void main() {
  test('convierte los avisos del servidor y el total sin leer (RF-82)', () async {
    late http.Request pedida;
    final repositorio = _repositorio((peticion) async {
      pedida = peticion;
      // Como lo devuelve `GET /notificaciones`: el paginador de Laravel más `sin_leer`.
      return http.Response(
        jsonEncode({
          'current_page': 1,
          'last_page': 1,
          'sin_leer': 3,
          'data': [
            {
              'notificacion_id': 8,
              'tipo': 'aprobacion',
              'titulo': 'Solicitud aprobada',
              'mensaje': 'Recoge el equipo en Audiovisual.',
              'solicitud_id': 25,
              'fecha_creacion': '2026-12-07T18:30:00.000000Z',
              'fecha_lectura': null,
            },
            {
              'notificacion_id': 7,
              'tipo': 'recordatorio',
              'titulo': 'Aviso general',
              'mensaje': 'Sin evento asociado.',
              'solicitud_id': null,
              'fecha_creacion': '2026-12-06T09:00:00.000000Z',
              'fecha_lectura': '2026-12-06T10:00:00.000000Z',
            },
          ],
        }),
        200,
      );
    });

    final bandeja = await repositorio.avisos();

    expect(pedida.url.path, endsWith('/notificaciones'));
    expect(pedida.headers['Authorization'], 'Bearer acceso-1');
    expect(bandeja.sinLeer, 3);
    final [nuevo, leido] = bandeja.avisos;
    expect(
      (nuevo.id, nuevo.titulo, nuevo.mensaje, nuevo.eventoId, nuevo.leido),
      (8, 'Solicitud aprobada', 'Recoge el equipo en Audiovisual.', 25, false),
    );
    expect(nuevo.fecha, DateTime.utc(2026, 12, 7, 18, 30).toLocal());
    expect((leido.eventoId, leido.leido), (null, true));
  });

  test('marca como leído un aviso o todos (RF-82)', () async {
    final pedidas = <String>[];
    final repositorio = _repositorio((peticion) async {
      pedidas.add('${peticion.method} ${peticion.url.path.split('/v1').last} ${peticion.headers['Authorization']}');
      return http.Response('', 204);
    });

    await repositorio.marcarLeido(8);
    await repositorio.marcarTodos();

    expect(pedidas, [
      'PATCH /notificaciones/8/leer Bearer acceso-1',
      'PATCH /notificaciones/leer-todas Bearer acceso-1',
    ]);
  });

  test('pide la página de avisos anteriores', () async {
    late Uri pedida;
    final repositorio = _repositorio((peticion) async {
      pedida = peticion.url;
      return http.Response(jsonEncode({'data': <Object>[], 'sin_leer': 0}), 200);
    });

    expect(await repositorio.anteriores(2), isEmpty);
    expect(pedida.queryParameters, {'page': '2'});
  });
}
