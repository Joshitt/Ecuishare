import 'dart:convert';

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
  @override
  Future<String?> leerAcceso() async => 'acceso-1';

  @override
  Future<String?> leerRenovacion() async => 'renovacion-1';

  @override
  Future<void> borrar() async {}

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {}
}

RepositorioEventosApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioEventosApi(
    ServicioEventos(api),
    RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()),
  );
}

http.Response _json(Object cuerpo, int codigo) =>
    http.Response(jsonEncode(cuerpo), codigo, headers: {'content-type': 'application/json; charset=utf-8'});

const _solicitud = {
  'id': 12,
  'nombre': 'Encuentro',
  'objetivo': 'Compartir',
  'fecha_recogida': '2026-11-26T15:00:00Z',
  'fecha_inicio': '2026-11-26T16:00:00Z',
  'fecha_fin': '2026-11-26T20:00:00Z',
  'fecha_devolucion': '2026-11-26T21:00:00Z',
  'estado': 'reservada',
  'partes': <Object>[],
};

void main() {
  test('el detalle trae lo que falta decidir; sin el campo, nada (RF-47)', () async {
    final respuestas = [
      {
        'data': _solicitud,
        'por_decidir': [
          {'id': 31, 'motivo': 'El equipo entra a mantenimiento'},
        ],
      },
      {'data': _solicitud},
    ];
    final repositorio = _repositorio((_) async => _json(respuestas.removeAt(0), 200));

    final cambio = (await repositorio.detalle(12)).porDecidir.single;

    expect((cambio.id, cambio.motivo), (31, 'El equipo entra a mantenimiento'));
    expect((await repositorio.detalle(12)).porDecidir, isEmpty);
  });

  test('continuar envía los cambios respondidos con su clave', () async {
    final repositorio = _repositorio((peticion) async {
      expect(peticion.method, 'POST');
      expect(peticion.url.path, endsWith('/solicitudes/12/continuar'));
      expect(peticion.headers['Authorization'], 'Bearer acceso-1');
      expect(peticion.headers['Idempotency-Key'], 'clave-1');
      expect(jsonDecode(peticion.body), {
        'cancelaciones': [31, 32],
      });
      return _json({'data': {}}, 200);
    });

    await repositorio.continuar(12, cambios: [31, 32], clave: 'clave-1');
  });
}
