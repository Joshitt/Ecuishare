/// Estados de una solicitud (RF-43.1). [codigo] es el valor que manda el servidor.
enum EstadoEvento {
  pendiente('pendiente_aprobacion'),
  enArbitraje('en_arbitraje'),
  confirmado('reservada'),
  enPrestamo('en_prestamo'),
  devuelto('devuelta'),
  cancelado('cancelada'),
  rechazado('rechazada'),
  expirado('expirada'),
  noRecogido('no_presento');

  const EstadoEvento(this.codigo);

  factory EstadoEvento.delCodigo(String codigo) => values.firstWhere((estado) => estado.codigo == codigo);

  final String codigo;
}

/// Un evento del solicitante; el servidor lo llama "solicitud".
class Evento {
  const Evento({
    required this.id,
    required this.nombre,
    required this.lugar,
    required this.inicio,
    required this.fin,
    required this.devolucion,
    required this.estado,
  });

  /// [json] es un elemento de `data` de `GET /solicitudes`.
  factory Evento.fromJson(Map<String, dynamic> json) {
    // El servidor manda UTC; se muestra en la hora del teléfono.
    DateTime fecha(String campo) => DateTime.parse(json[campo] as String).toLocal();
    return Evento(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      // El servidor permite registrar un evento sin lugar.
      lugar: json['lugar'] as String? ?? '',
      inicio: fecha('fecha_inicio'),
      fin: fecha('fecha_fin'),
      devolucion: fecha('fecha_devolucion'),
      estado: EstadoEvento.delCodigo(json['estado'] as String),
    );
  }

  static const _cerrados = {
    EstadoEvento.devuelto,
    EstadoEvento.cancelado,
    EstadoEvento.rechazado,
    EstadoEvento.expirado,
    EstadoEvento.noRecogido,
  };

  /// "Pasados" en [ahora]: cerrados o con la fecha de devolución vencida (RF-43 modificado).
  bool yaPaso(DateTime ahora) => _cerrados.contains(estado) || devolucion.isBefore(ahora);

  final int id;
  final String nombre;
  final String lugar;
  final DateTime inicio;
  final DateTime fin;
  final DateTime devolucion;
  final EstadoEvento estado;
}
