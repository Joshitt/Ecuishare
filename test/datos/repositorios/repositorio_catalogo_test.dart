import 'dart:convert';

import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/intervalo_rechazado.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_catalogo.dart';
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

/// Un elemento de `data` de `GET /articulos`.
Map<String, dynamic> _articulo(int id, String nombre, {String? tipo = 'espacio', int libres = 1}) => {
      'id': id,
      'nombre': nombre,
      'area': 'Logística',
      'categoria': 'Salas',
      'tipo': 'diferenciada',
      'tipo_categoria': ?tipo,
      'capacidad': 1,
      'libres': libres,
    };

http.Response _pagina(List<Map<String, dynamic>> datos, {int numero = 1, int ultima = 1}) => http.Response.bytes(
      utf8.encode(jsonEncode({
        'data': datos,
        'meta': {'current_page': numero, 'last_page': ultima},
      })),
      200,
      headers: {'content-type': 'application/json'},
    );

RepositorioCatalogoApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioCatalogoApi(
    ServicioCatalogo(api),
    RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()),
  );
}

final _recogida = DateTime.utc(2026, 12, 10, 15);
final _devolucion = DateTime.utc(2026, 12, 10, 21, 30);

void main() {
  test('pide el catálogo del intervalo en UTC y se queda con los espacios libres de todas las páginas', () async {
    final pedidas = <String>[];
    final repositorio = _repositorio((peticion) async {
      expect(peticion.url.path, endsWith('/articulos'));
      expect(peticion.url.queryParameters['desde'], '2026-12-10T15:00:00Z');
      expect(peticion.url.queryParameters['hasta'], '2026-12-10T21:30:00Z');
      expect(peticion.url.queryParameters['per_page'], '50');
      expect(peticion.headers['Authorization'], 'Bearer acceso-1');
      final pagina = peticion.url.queryParameters['page']!;
      pedidas.add(pagina);
      return pagina == '1'
          ? _pagina([
              _articulo(1, 'Auditorio'),
              _articulo(2, 'Proyector', tipo: 'equipo'),
              _articulo(3, 'Sillas', tipo: 'material', libres: 10),
              _articulo(4, 'Sala ocupada', libres: 0),
            ], ultima: 2)
          : _pagina([_articulo(5, 'Sala 02')], numero: 2, ultima: 2);
    });

    // La hora del teléfono se convierte a UTC.
    final espacios = await repositorio.espaciosDisponibles(_recogida.toLocal(), _devolucion.toLocal());

    expect(pedidas, ['1', '2']);
    expect(espacios.map((e) => (e.id, e.nombre, e.area)), [(1, 'Auditorio', 'Logística'), (5, 'Sala 02', 'Logística')]);
  });

  test('si el catálogo no indica el tipo, la función no está disponible', () async {
    final repositorio = _repositorio((_) async => _pagina([_articulo(1, 'Auditorio', tipo: null)]));

    await expectLater(repositorio.espaciosDisponibles(_recogida, _devolucion), throwsA(isA<FuncionNoDisponible>()));
  });

  test('un 422 es un intervalo que el servidor no admite; un 404, función no disponible', () async {
    final rechazado = _repositorio((_) async => http.Response('{"error":{"codigo":"VALIDACION"}}', 422));
    await expectLater(rechazado.espaciosDisponibles(_recogida, _devolucion), throwsA(isA<IntervaloRechazado>()));

    final ausente = _repositorio((_) async => http.Response('', 404));
    await expectLater(ausente.espaciosDisponibles(_recogida, _devolucion), throwsA(isA<FuncionNoDisponible>()));
  });
}
