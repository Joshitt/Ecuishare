import 'dart:convert';

import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_eventos.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _AlmacenFalso implements AlmacenTokens {
  String? acceso = 'acceso-1';

  @override
  Future<String?> leerAcceso() async => acceso;

  @override
  Future<String?> leerRenovacion() async => 'renovacion-1';

  @override
  Future<void> borrar() async => acceso = null;

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async => this.acceso = acceso;
}

/// Una página como las del paginador de Laravel.
http.Response _pagina(int numero, {required int ultima}) => http.Response(
      jsonEncode({
        'data': [
          {
            'id': numero,
            'nombre': 'Evento $numero',
            'lugar': 'Sala 01',
            'fecha_inicio': '2026-11-26T16:00:00Z',
            'fecha_fin': '2026-11-26T20:00:00Z',
            'fecha_devolucion': '2026-11-26T21:00:00Z',
            'estado': 'reservada',
          },
        ],
        'meta': {'current_page': numero, 'last_page': ultima},
      }),
      200,
    );

RepositorioEventosApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioEventosApi(
    ServicioEventos(api),
    RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()),
  );
}

void main() {
  test('pide todas las páginas de mis solicitudes con el token de acceso', () async {
    final pedidas = <String>[];
    final repositorio = _repositorio((peticion) async {
      expect(peticion.url.path, endsWith('/solicitudes'));
      expect(peticion.url.queryParameters['per_page'], '100');
      expect(peticion.headers['Authorization'], 'Bearer acceso-1');
      pedidas.add(peticion.url.queryParameters['page']!);
      return _pagina(int.parse(peticion.url.queryParameters['page']!), ultima: 3);
    });

    final eventos = await repositorio.misEventos();

    expect(pedidas, ['1', '2', '3']);
    expect(eventos.map((e) => e.nombre), ['Evento 1', 'Evento 2', 'Evento 3']);
  });

  test('con el token vencido (401) renueva la sesión y trae los eventos', () async {
    final repositorio = _repositorio((peticion) async {
      if (peticion.url.path.endsWith('/auth/refresh')) {
        return http.Response('{"data":{"access_token":"acceso-2","refresh_token":"renovacion-2"}}', 200);
      }
      if (peticion.headers['Authorization'] != 'Bearer acceso-2') {
        return http.Response('{"message":"TOKEN_VENCIDO"}', 401);
      }
      return _pagina(1, ultima: 1);
    });

    expect(await repositorio.misEventos(), hasLength(1));
  });

  test('si el servidor no ofrece la consulta, es "no disponible"; otro fallo es un error', () async {
    for (final codigo in [404, 405, 501, 503]) {
      final repositorio = _repositorio((_) async => http.Response('', codigo));
      await expectLater(repositorio.misEventos(), throwsA(isA<FuncionNoDisponible>()), reason: '$codigo');
    }
    final caido = _repositorio((_) async => http.Response('{"message":"Server Error"}', 500));
    await expectLater(caido.misEventos(), throwsA(isNot(isA<FuncionNoDisponible>())));
  });

  test('pide el detalle de una solicitud con el token de acceso', () async {
    final repositorio = _repositorio((peticion) async {
      expect(peticion.url.path, endsWith('/solicitudes/12'));
      expect(peticion.headers['Authorization'], 'Bearer acceso-1');
      return http.Response(
        jsonEncode({
          'data': {
            'id': 12,
            'nombre': 'Encuentro',
            'objetivo': 'Compartir proyectos',
            'justificacion': null,
            'lugar': 'Sala 01',
            'fecha_recogida': '2026-11-26T15:00:00Z',
            'fecha_inicio': '2026-11-26T16:00:00Z',
            'fecha_fin': '2026-11-26T20:00:00Z',
            'fecha_devolucion': '2026-11-26T21:00:00Z',
            'estado': 'reservada',
            'partes': <dynamic>[],
          },
        }),
        200,
      );
    });

    expect((await repositorio.detalle(12)).objetivo, 'Compartir proyectos');
  });

  test('si el detalle no existe en el servidor, es "no disponible"', () async {
    final repositorio = _repositorio((_) async => http.Response('', 404));

    await expectLater(repositorio.detalle(12), throwsA(isA<FuncionNoDisponible>()));
  });
}
