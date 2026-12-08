import 'package:app/datos/modelos/evento.dart';
import 'package:flutter_test/flutter_test.dart';

// Un elemento de `data` de `GET /solicitudes`, con la forma de SolicitudResource.
Map<String, dynamic> _solicitud({String estado = 'reservada'}) => {
      'id': 12,
      'nombre': 'Encuentro de innovación',
      'objetivo': 'Compartir proyectos',
      'justificacion': 'Actividad del semestre',
      'lugar': 'Espacio Central · Sala 01',
      'fecha_recogida': '2026-11-26T15:00:00Z',
      'fecha_inicio': '2026-11-26T16:00:00Z',
      'fecha_fin': '2026-11-26T20:00:00Z',
      'fecha_devolucion': '2026-11-26T21:00:00Z',
      'fecha_expiracion_retencion': null,
      'estado': estado,
      'partes': <dynamic>[],
      'renglones': <dynamic>[],
    };

void main() {
  test('convierte una solicitud del servidor, con las fechas en la hora del teléfono', () {
    final evento = Evento.fromJson(_solicitud());

    expect(evento.id, 12);
    expect(evento.nombre, 'Encuentro de innovación');
    expect(evento.lugar, 'Espacio Central · Sala 01');
    expect(evento.estado, EstadoEvento.confirmado);
    expect(evento.inicio.isUtc, isFalse);
    expect(evento.inicio.isAtSameMomentAs(DateTime.utc(2026, 11, 26, 16)), isTrue);
    expect(evento.fin.isAtSameMomentAs(DateTime.utc(2026, 11, 26, 20)), isTrue);
    expect(evento.devolucion.isAtSameMomentAs(DateTime.utc(2026, 11, 26, 21)), isTrue);
  });

  test('reconoce los nueve estados del servidor', () {
    const esperados = {
      'pendiente_aprobacion': EstadoEvento.pendiente,
      'en_arbitraje': EstadoEvento.enArbitraje,
      'reservada': EstadoEvento.confirmado,
      'en_prestamo': EstadoEvento.enPrestamo,
      'devuelta': EstadoEvento.devuelto,
      'cancelada': EstadoEvento.cancelado,
      'rechazada': EstadoEvento.rechazado,
      'expirada': EstadoEvento.expirado,
      'no_presento': EstadoEvento.noRecogido,
    };

    for (final MapEntry(:key, :value) in esperados.entries) {
      expect(Evento.fromJson(_solicitud(estado: key)).estado, value, reason: key);
    }
  });
}
