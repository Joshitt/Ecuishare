/// Un renglón de lo que está por entregarse (RF-13).
class ArticuloEntrega {
  const ArticuloEntrega({required this.nombre, required this.cantidad, this.excluidas = 0, this.motivo});

  factory ArticuloEntrega.fromJson(Map<String, dynamic> json) {
    final cantidad = json['cantidad'] as int;
    final motivo = json['motivo'] as String?;
    final reservada = json['cantidad_reservada'] as int?;
    return ArticuloEntrega(
      nombre: json['nombre'] as String,
      cantidad: cantidad,
      // Un servidor sin `cantidad_reservada` solo deja saber que hubo exclusión por el motivo.
      excluidas: reservada != null ? reservada - cantidad : (motivo != null ? 1 : 0),
      motivo: motivo,
    );
  }

  final String nombre;

  /// Unidades que se reciben.
  final int cantidad;

  /// Unidades reservadas que el encargado no entrega.
  final int excluidas;

  /// Por qué no se entregan.
  final String? motivo;
}

/// Lo que el servidor dice de un QR vigente (`POST /qr/validar`).
class EntregaQr {
  const EntregaQr({required this.articulos, required this.confirmacion, this.esDevolucion = false});

  factory EntregaQr.fromJson(Map<String, dynamic> json) {
    final esDevolucion = json['tipo'] == 'devolucion';
    return EntregaQr(
      esDevolucion: esDevolucion,
      // Los renglones de una devolución tienen otra forma (historia #15).
      articulos: esDevolucion
          ? const []
          : (json['articulos'] as List).cast<Map<String, dynamic>>().map(ArticuloEntrega.fromJson).toList(),
      confirmacion: json['confirmacion'] as String,
    );
  }

  final List<ArticuloEntrega> articulos;

  /// Firma del servidor que prueba que se revisó la lista; va con la aceptación.
  final String confirmacion;

  final bool esDevolucion;
}
