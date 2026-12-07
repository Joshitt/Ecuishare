import 'dart:convert';

import 'package:app/datos/modelos/codigo_no_valido.dart';
import 'package:app/datos/modelos/entrega_qr.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/qr_pendiente.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_qr.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_qr.dart';
import 'package:app/nucleo/almacen_pendiente.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _codigo = '0123456789abcdef0123456789abcdef';

class _AlmacenFalso implements AlmacenTokens, AlmacenPendiente {
  String? pendiente;

  @override
  Future<String?> leerAcceso() async => 'acceso';
  @override
  Future<String?> leerRenovacion() async => 'renovacion';
  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {}
  @override
  Future<void> borrar() async {}

  @override
  Future<void> guardarPendiente(String valor) async => pendiente = valor;
  @override
  Future<String?> leerPendiente() async => pendiente;
  @override
  Future<void> borrarPendiente() async => pendiente = null;
}

http.Response _json(Object cuerpo, [int estado = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(cuerpo)), estado, headers: {'content-type': 'application/json; charset=utf-8'});

http.Response _error(int estado, String codigo, String mensaje) =>
    _json({'error': {'codigo': codigo, 'mensaje': mensaje, 'detalles': <String, dynamic>{}}}, estado);

/// Respuesta de `POST /qr/validar` (QrPrestamoService y EntregaDefinitivaService::vista).
Map<String, dynamic> _validacion({String tipo = 'entrega'}) => {
  'data': {
    'tipo': tipo,
    'id': 4,
    'parte_id': 7,
    'estado': 'pendiente',
    'expira_en': '2026-12-07T18:00:00Z',
    'confirmada_en': null,
    'articulos': [
      {'ocupacion_id': 1, 'articulo_id': 2, 'nombre': 'Proyector', 'cantidad_reservada': 3, 'cantidad': 2, 'motivo': 'Sin cable'},
      {'ocupacion_id': 5, 'articulo_id': 6, 'nombre': 'Mesa', 'cantidad_reservada': 4, 'cantidad': 4, 'motivo': null},
    ],
    'confirmacion': 'f1rm4',
  },
};

void main() {
  late _AlmacenFalso almacen;
  late List<http.Request> peticiones;

  RepositorioQrApi repositorio(http.Response Function() respuesta) {
    final cliente = ClienteApi(
      cliente: MockClient((peticion) async {
        peticiones.add(peticion);
        return respuesta();
      }),
    );
    return RepositorioQrApi(ServicioQr(cliente), RepositorioSesion(ServicioAutenticacion(cliente), almacen), almacen);
  }

  setUp(() {
    almacen = _AlmacenFalso();
    peticiones = [];
  });

  test('validar manda el código en el cuerpo, nunca en la URL, y convierte la lista', () async {
    final entrega = await repositorio(() => _json(_validacion())).validar(_codigo);

    expect(peticiones.single.url.path, endsWith('/qr/validar'));
    expect(peticiones.single.url.toString(), isNot(contains(_codigo)));
    expect(jsonDecode(peticiones.single.body), {'token': _codigo});
    expect(entrega.esDevolucion, isFalse);
    expect(entrega.confirmacion, 'f1rm4');
    final proyector = entrega.articulos.first;
    expect((proyector.nombre, proyector.cantidad, proyector.excluidas, proyector.motivo), ('Proyector', 2, 1, 'Sin cable'));
    expect(entrega.articulos.last.excluidas, 0);
  });

  test('un QR de devolución se reconoce como tal', () async {
    final respuesta = _validacion(tipo: 'devolucion');
    (respuesta['data'] as Map<String, dynamic>)['articulos'] = <Object>[];

    expect((await repositorio(() => _json(respuesta)).validar(_codigo)).esDevolucion, isTrue);
  });

  test('una devolución trae cada renglón con su cantidad, condición y nota', () async {
    // DevolucionDefinitivaService::vista: un renglón por ocupación y condición.
    final respuesta = _validacion(tipo: 'devolucion');
    (respuesta['data'] as Map<String, dynamic>)['articulos'] = [
      {'ocupacion_id': 1, 'cantidad': 2, 'condicion': 'ok', 'nota': null, 'articulo_id': 2, 'nombre': 'Proyector'},
      {'ocupacion_id': 1, 'cantidad': 1, 'condicion': 'danado', 'nota': 'Lente rayado', 'articulo_id': 2, 'nombre': 'Proyector'},
      {'ocupacion_id': 5, 'cantidad': 4, 'condicion': 'no_devuelto', 'nota': 'Faltan', 'articulo_id': 6, 'nombre': 'Mesa'},
    ];

    final devolucion = await repositorio(() => _json(respuesta)).validar(_codigo);

    expect(devolucion.confirmacion, 'f1rm4');
    expect(devolucion.devueltos.map((a) => (a.nombre, a.cantidad, a.condicion, a.nota)), [
      ('Proyector', 2, CondicionDevolucion.bien, null),
      ('Proyector', 1, CondicionDevolucion.danado, 'Lente rayado'),
      ('Mesa', 4, CondicionDevolucion.noDevuelto, 'Faltan'),
    ]);
  });

  test('aceptar manda la confirmación con la clave de idempotencia', () async {
    await repositorio(() => _json({'data': {'estado': 'confirmada'}}))
        .aceptar(_codigo, confirmacion: 'f1rm4', clave: 'app-clave-123');

    final peticion = peticiones.single;
    expect(peticion.url.path, endsWith('/qr/aceptar'));
    expect(peticion.headers['Idempotency-Key'], 'app-clave-123');
    expect(jsonDecode(peticion.body), {'token': _codigo, 'confirmacion': 'f1rm4', 'aceptar': true});
  });

  test('un código inexistente, vencido o mal formado no es válido', () async {
    for (final estado in [404, 410, 422]) {
      await expectLater(repositorio(() => _error(estado, 'X', 'x')).validar(_codigo), throwsA(isA<CodigoNoValido>()));
    }
  });

  test('un QR ajeno o fuera de horario muestra la explicación del servidor', () async {
    for (final estado in [403, 409]) {
      await expectLater(
        repositorio(() => _error(estado, 'X', 'Este código no corresponde a tu solicitud'))
            .aceptar(_codigo, confirmacion: 'f', clave: 'app-clave-123'),
        throwsA(isA<SolicitudRechazada>().having((r) => r.mensaje, 'mensaje', 'Este código no corresponde a tu solicitud')),
      );
    }
  });

  test('si el servidor no ofrece la función lo dice, y el mensaje de error no lleva el código', () async {
    await expectLater(repositorio(() => http.Response('', 503)).validar(_codigo), throwsA(isA<FuncionNoDisponible>()));
    await expectLater(
      repositorio(() => http.Response('', 500)).validar(_codigo),
      throwsA(predicate((e) => !e.toString().contains(_codigo))),
    );
  });

  test('el pendiente se guarda, se recupera con su clave y se borra', () async {
    final repo = repositorio(() => http.Response('', 200));
    await repo.guardarPendiente(const QrPendiente(codigo: _codigo, confirmacion: 'f', clave: 'app-clave-123'));

    final pendiente = (await repo.pendiente())!;
    expect((pendiente.codigo, pendiente.confirmacion, pendiente.clave), (_codigo, 'f', 'app-clave-123'));

    await repo.borrarPendiente();
    expect(await repo.pendiente(), isNull);
  });

  test('el pendiente de una devolución recuerda que lo es', () async {
    final repo = repositorio(() => http.Response('', 200));
    await repo.guardarPendiente(
      const QrPendiente(codigo: _codigo, confirmacion: 'f', clave: 'app-clave-123', esDevolucion: true),
    );

    expect((await repo.pendiente())!.esDevolucion, isTrue);
  });

  test('un pendiente ilegible se trata como si no hubiera', () async {
    almacen.pendiente = 'basura';

    expect(await repositorio(() => http.Response('', 200)).pendiente(), isNull);
  });
}
