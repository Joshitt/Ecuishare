/// Un aviso de la bandeja (RF-82); el servidor lo llama "notificación".
class Aviso {
  const Aviso({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.fecha,
    required this.leido,
    this.eventoId,
    this.tipo = '',
  });

  /// [json] es un elemento de `data` de `GET /notificaciones`.
  factory Aviso.fromJson(Map<String, dynamic> json) => Aviso(
        id: json['notificacion_id'] as int,
        titulo: json['titulo'] as String,
        mensaje: json['mensaje'] as String,
        // El servidor manda UTC; se muestra en la hora del teléfono.
        fecha: DateTime.parse(json['fecha_creacion'] as String).toLocal(),
        leido: json['fecha_lectura'] != null,
        eventoId: json['solicitud_id'] as int?,
        tipo: json['tipo'] as String,
      );

  final int id;
  final String titulo;
  final String mensaje;
  final DateTime fecha;
  final bool leido;

  /// Código del servidor (`aprobacion`, `rechazo`...): decide el icono.
  final String tipo;

  /// Hay avisos que no son de ningún evento.
  final int? eventoId;

  Aviso comoLeido() =>
      Aviso(id: id, titulo: titulo, mensaje: mensaje, fecha: fecha, leido: true, eventoId: eventoId, tipo: tipo);
}
