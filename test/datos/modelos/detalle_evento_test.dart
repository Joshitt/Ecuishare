import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:flutter_test/flutter_test.dart';

// Una ocupación como la manda `GET /solicitudes/{id}` al solicitante.
Map<String, dynamic> _ocupacion(
  int id, {
  String articulo = 'Proyector',
  bool esEspacio = false,
  int cantidad = 1,
  String estado = 'retenida',
  String? motivo,
  int entregada = 0,
  int? sustituyeA,
}) =>
    {
      'id': id,
      'articulo_id': 7,
      'articulo': articulo,
      'es_espacio': esEspacio,
      'cantidad': cantidad,
      'estado': estado,
      'motivo_liberacion': motivo,
      'cantidad_entregada': entregada,
      'sustituye_a_id': sustituyeA,
    };

Map<String, dynamic> _solicitud(List<Map<String, dynamic>> ocupaciones) => {
      'id': 12,
      'nombre': 'Encuentro de innovación',
      'objetivo': 'Compartir proyectos',
      'justificacion': 'Actividad del semestre',
      'lugar': 'Sala 01',
      'fecha_recogida': '2026-11-26T15:00:00Z',
      'fecha_inicio': '2026-11-26T16:00:00Z',
      'fecha_fin': '2026-11-26T20:00:00Z',
      'fecha_devolucion': '2026-11-26T21:00:00Z',
      'estado': 'pendiente_aprobacion',
      'partes': [
        {
          'id': 3,
          'area': 'Audiovisuales',
          'estado': 'rechazada',
          'motivo_rechazo': 'Sin personal ese día',
          'ocupaciones': ocupaciones,
        },
      ],
    };

void main() {
  test('convierte el detalle con sus áreas, artículos, espacio y lo entregado', () {
    final detalle = DetalleEvento.fromJson(_solicitud([
      _ocupacion(1, articulo: 'Sala 01', esEspacio: true),
      _ocupacion(2, cantidad: 2, estado: 'en_prestamo', entregada: 2),
    ]));

    expect(detalle.evento.nombre, 'Encuentro de innovación');
    expect(detalle.objetivo, 'Compartir proyectos');
    expect(detalle.justificacion, 'Actividad del semestre');
    expect(detalle.recogida.isAtSameMomentAs(DateTime.utc(2026, 11, 26, 15)), isTrue);
    final parte = detalle.partes.single;
    expect(parte.area, 'Audiovisuales');
    expect(parte.estado, EstadoEvento.rechazado);
    expect(parte.motivoRechazo, 'Sin personal ese día');
    expect(
      parte.articulos.map((a) => (a.ocupacionId, a.nombre, a.esEspacio, a.unidades, a.estado, a.entregadas)),
      [
        (1, 'Sala 01', true, 1, EstadoUnidades.porAprobar, 0),
        (2, 'Proyector', false, 2, EstadoUnidades.enPrestamo, 2),
      ],
    );
  });

  test('las unidades de un registro sustituido se cuentan una sola vez', () {
    // De 3 se canceló 1 (quedan 2 reservadas) y de otras 2 se cedieron todas a un registro nuevo.
    final detalle = DetalleEvento.fromJson(_solicitud([
      _ocupacion(1, cantidad: 3, estado: 'liberada', motivo: 'cancelacion'),
      _ocupacion(2, cantidad: 2, estado: 'reservada', sustituyeA: 1),
      _ocupacion(3, cantidad: 2, estado: 'liberada', motivo: 'devolucion', entregada: 2),
      _ocupacion(4, cantidad: 2, estado: 'en_prestamo', entregada: 2, sustituyeA: 3),
    ]));

    expect(detalle.partes.single.articulos.map((a) => (a.ocupacionId, a.unidades, a.estado)), [
      (1, 1, EstadoUnidades.cancelado),
      (2, 2, EstadoUnidades.reservado),
      (4, 2, EstadoUnidades.enPrestamo),
    ]);
  });

  test('reconoce por qué se liberaron unas unidades', () {
    const motivos = {
      'rechazo': EstadoUnidades.rechazado,
      'expiracion': EstadoUnidades.expirado,
      'cancelacion': EstadoUnidades.cancelado,
      'desplazamiento': EstadoUnidades.desplazado,
      'arbitraje': EstadoUnidades.cedido,
      'no_presento': EstadoUnidades.noRecogido,
      'devolucion': EstadoUnidades.devuelto,
      'exclusion_entrega': EstadoUnidades.noEntregado,
    };

    for (final MapEntry(:key, :value) in motivos.entries) {
      final detalle = DetalleEvento.fromJson(_solicitud([_ocupacion(1, estado: 'liberada', motivo: key)]));
      expect(detalle.partes.single.articulos.single.estado, value, reason: key);
    }
  });

  test('sin lugar ni justificación (el servidor los permite) quedan vacíos', () {
    final json = _solicitud([])
      ..['lugar'] = null
      ..['justificacion'] = null;

    final detalle = DetalleEvento.fromJson(json);

    expect(detalle.evento.lugar, isEmpty);
    expect(detalle.justificacion, isNull);
  });

  test('un servidor que no manda los nombres es "no disponible"', () {
    final sinNombre = _ocupacion(1)..remove('articulo');

    expect(() => DetalleEvento.fromJson(_solicitud([sinNombre])), throwsA(isA<FuncionNoDisponible>()));
  });

  // RF-84: qué se puede cancelar y cuándo.
  const plazo = {'tardia_desde': '2026-11-25T15:00:00Z', 'registra_falta': true};
  final antes = DateTime.utc(2026, 11, 24);

  DetalleEvento cancelable(
    List<Map<String, dynamic>> ocupaciones, {
    String estado = 'reservada',
    String estadoParte = 'reservada',
    Map<String, dynamic>? cancelacion = plazo,
  }) {
    final json = _solicitud(ocupaciones)..['estado'] = estado;
    ((json['partes'] as List).single as Map<String, dynamic>)['estado'] = estadoParte;
    return DetalleEvento.fromJson(json, cancelacion: cancelacion);
  }

  test('se cancela un evento pendiente o confirmado antes de la recogida', () {
    for (final estado in ['pendiente_aprobacion', 'reservada']) {
      final detalle = cancelable([_ocupacion(1, estado: 'reservada')], estado: estado);

      expect(detalle.admiteCancelacion(antes), isTrue, reason: estado);
      expect(detalle.admiteCancelacion(DateTime.utc(2026, 11, 26, 15)), isFalse, reason: 'ya es la recogida');
    }
  });

  test('no se ofrece cancelar cuando el servidor la rechazaría o no informa el plazo', () {
    final reservada = _ocupacion(1, estado: 'reservada');
    final casos = {
      'cerrado': cancelable([reservada], estado: 'cancelada'),
      'en préstamo': cancelable([reservada], estado: 'en_prestamo'),
      'en arbitraje': cancelable([reservada], estadoParte: 'en_arbitraje'),
      'con unidades entregadas': cancelable([reservada, _ocupacion(2, estado: 'en_prestamo', entregada: 1)]),
      'sin nada vigente': cancelable([_ocupacion(1, estado: 'liberada', motivo: 'cancelacion')]),
      'sin plazo': cancelable([reservada], cancelacion: null),
    };

    for (final MapEntry(key: caso, value: detalle) in casos.entries) {
      expect(detalle.admiteCancelacion(antes), isFalse, reason: caso);
    }
  });

  test('por separado se cancela lo vigente, nunca el espacio', () {
    final detalle = cancelable([
      _ocupacion(1, esEspacio: true, estado: 'reservada'),
      _ocupacion(2, cantidad: 2, estado: 'reservada'),
      _ocupacion(3, estado: 'retenida'),
      _ocupacion(4, estado: 'liberada', motivo: 'rechazo'),
    ]);

    final articulos = detalle.partes.single.articulos;
    expect(articulos.where((a) => a.cancelablePorSeparado).map((a) => a.ocupacionId), [2, 3]);
    expect(detalle.unidadesVigentes, 4);
  });

  test('deja falta solo pasado el límite del servidor y si la institución las registra', () {
    final limite = DateTime.utc(2026, 11, 25, 15);
    final conFaltas = cancelable([_ocupacion(1)]).plazoCancelacion!;
    final sinFaltas =
        cancelable([_ocupacion(1)], cancelacion: {...plazo, 'registra_falta': false}).plazoCancelacion!;

    expect(conFaltas.dejaFalta(limite), isFalse);
    expect(conFaltas.dejaFalta(limite.add(const Duration(seconds: 1))), isTrue);
    expect(sinFaltas.dejaFalta(limite.add(const Duration(hours: 1))), isFalse);
  });
}
