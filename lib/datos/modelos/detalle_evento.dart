import 'evento.dart';
import 'funcion_no_disponible.dart';

/// Cómo van unas unidades pedidas.
enum EstadoUnidades {
  porAprobar,
  reservado,
  enPrestamo,
  devuelto,
  cancelado,
  rechazado,
  expirado,
  desplazado,
  cedido,
  noRecogido,
  noEntregado,
}

/// Unidades de un artículo (o el espacio) que están en la misma situación.
class ArticuloEvento {
  const ArticuloEvento({
    required this.ocupacionId,
    required this.nombre,
    required this.esEspacio,
    required this.unidades,
    required this.estado,
    required this.entregadas,
  });

  /// Registro del servidor al que se refiere (sirve para cancelar, RF-84).
  final int ocupacionId;
  final String nombre;
  final bool esEspacio;
  final int unidades;
  final EstadoUnidades estado;
  final int entregadas;
}

/// Lo que se pidió a un área y lo que esta resolvió.
class ParteEvento {
  const ParteEvento({required this.area, required this.estado, this.motivoRechazo, required this.articulos});

  factory ParteEvento.fromJson(Map<String, dynamic> json) {
    final ocupaciones = (json['ocupaciones'] as List).cast<Map<String, dynamic>>();
    // Al cancelar, entregar o devolver en parte, el servidor cierra el registro y crea otro
    // con el resto: del original solo cuentan las unidades que no pasaron al nuevo.
    final sustituidas = <int, int>{};
    for (final ocupacion in ocupaciones) {
      final original = ocupacion['sustituye_a_id'] as int?;
      if (original != null) {
        sustituidas[original] = (sustituidas[original] ?? 0) + (ocupacion['cantidad'] as int);
      }
    }
    return ParteEvento(
      area: _exigido<String>(json, 'area'),
      estado: EstadoEvento.delCodigo(json['estado'] as String),
      motivoRechazo: json['motivo_rechazo'] as String?,
      articulos: [
        for (final ocupacion in ocupaciones)
          if ((ocupacion['cantidad'] as int) - (sustituidas[ocupacion['id']] ?? 0) case final unidades when unidades > 0)
            ArticuloEvento(
              ocupacionId: ocupacion['id'] as int,
              nombre: _exigido<String>(ocupacion, 'articulo'),
              esEspacio: _exigido<bool>(ocupacion, 'es_espacio'),
              unidades: unidades,
              estado: _estadoUnidades(ocupacion),
              entregadas: _exigido<int>(ocupacion, 'cantidad_entregada'),
            ),
      ],
    );
  }

  final String area;
  final EstadoEvento estado;
  final String? motivoRechazo;
  final List<ArticuloEvento> articulos;

  /// Un servidor sin estos campos todavía no ofrece el detalle.
  static T _exigido<T>(Map<String, dynamic> json, String campo) =>
      json[campo] as T? ?? (throw const FuncionNoDisponible());

  static EstadoUnidades _estadoUnidades(Map<String, dynamic> ocupacion) => switch (ocupacion['estado']) {
        'retenida' => EstadoUnidades.porAprobar,
        'reservada' => EstadoUnidades.reservado,
        'en_prestamo' => EstadoUnidades.enPrestamo,
        _ => switch (ocupacion['motivo_liberacion']) {
            'devolucion' => EstadoUnidades.devuelto,
            'rechazo' => EstadoUnidades.rechazado,
            'expiracion' => EstadoUnidades.expirado,
            'desplazamiento' => EstadoUnidades.desplazado,
            'arbitraje' => EstadoUnidades.cedido,
            'no_presento' => EstadoUnidades.noRecogido,
            'exclusion_entrega' => EstadoUnidades.noEntregado,
            _ => EstadoUnidades.cancelado,
          },
      };
}

/// Todo lo que se pidió en un evento (RF-43.3).
class DetalleEvento {
  const DetalleEvento({
    required this.evento,
    required this.objetivo,
    this.justificacion,
    required this.recogida,
    required this.partes,
  });

  /// [json] es `data` de `GET /solicitudes/{id}`.
  factory DetalleEvento.fromJson(Map<String, dynamic> json) => DetalleEvento(
        evento: Evento.fromJson(json),
        objetivo: json['objetivo'] as String,
        justificacion: json['justificacion'] as String?,
        recogida: DateTime.parse(json['fecha_recogida'] as String).toLocal(),
        partes: (json['partes'] as List).cast<Map<String, dynamic>>().map(ParteEvento.fromJson).toList(),
      );

  final Evento evento;
  final String objetivo;
  final String? justificacion;
  final DateTime recogida;
  final List<ParteEvento> partes;
}
