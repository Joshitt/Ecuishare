import 'dart:convert';

import 'package:app/datos/modelos/solicitud_rechazada.dart';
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

void main() {
  test('cancela el evento completo, o solo unas unidades, con su motivo y su clave (RF-84)', () async {
    final enviados = <Object?>[];
    final repositorio = _repositorio((peticion) async {
      expect(peticion.method, 'POST');
      expect(peticion.url.path, endsWith('/solicitudes/12/cancelaciones'));
      expect(peticion.headers['Authorization'], 'Bearer acceso-1');
      expect(peticion.headers['Idempotency-Key'], 'clave-1');
      enviados.add(jsonDecode(peticion.body));
      return _json({'data': {}}, 201);
    });

    await repositorio.cancelar(12, motivo: 'Se suspendió', clave: 'clave-1');
    await repositorio.cancelar(12, motivo: 'Sobra una', unidades: (ocupacionId: 7, cantidad: 1), clave: 'clave-1');

    expect(enviados, [
      {'es_total': true, 'motivo': 'Se suspendió'},
      {
        'es_total': false,
        'motivo': 'Sobra una',
        'ocupaciones': [
          {'ocupacion_id': 7, 'cantidad': 1},
        ],
      },
    ]);
  });

  test('si el servidor la rechaza, entrega su aviso', () async {
    final casos = {
      _json({
        'error': {'codigo': 'TRANSICION_INVALIDA', 'mensaje': 'La recogida ya comenzó.', 'detalles': {}},
      }, 409): 'La recogida ya comenzó.',
      _json({
        'error': {
          'codigo': 'VALIDACION',
          'mensaje': 'Revisa los campos marcados',
          'detalles': {
            'ocupaciones': ['La cantidad no está disponible para cancelar.'],
          },
        },
      }, 422): 'La cantidad no está disponible para cancelar.',
    };

    for (final MapEntry(key: respuesta, value: aviso) in casos.entries) {
      final repositorio = _repositorio((_) async => respuesta);

      await expectLater(
        repositorio.cancelar(12, motivo: 'x', clave: 'c'),
        throwsA(isA<SolicitudRechazada>().having((e) => e.mensaje, 'mensaje', aviso)),
      );
    }
  });

  test('el detalle trae el plazo para cancelar que informa el servidor', () async {
    final repositorio = _repositorio((_) async => _json({
          'data': {
            'id': 12,
            'nombre': 'Encuentro',
            'objetivo': 'Compartir',
            'fecha_recogida': '2026-11-26T15:00:00Z',
            'fecha_inicio': '2026-11-26T16:00:00Z',
            'fecha_fin': '2026-11-26T20:00:00Z',
            'fecha_devolucion': '2026-11-26T21:00:00Z',
            'estado': 'reservada',
            'partes': <Object>[],
          },
          'cancelacion': {'tardia_desde': '2026-11-25T15:00:00Z', 'registra_falta': true},
        }, 200));

    final plazo = (await repositorio.detalle(12)).plazoCancelacion!;

    expect(plazo.tardiaDesde.isAtSameMomentAs(DateTime.utc(2026, 11, 25, 15)), isTrue);
    expect(plazo.registraFalta, isTrue);
  });
}
