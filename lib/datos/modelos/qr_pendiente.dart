/// Una operación de QR que espera conexión (RNF-14): validar el [codigo] o,
/// si ya se confirmó la lista, aceptar la entrega o la devolución.
class QrPendiente {
  const QrPendiente({required this.codigo, this.confirmacion, this.clave, this.esDevolucion = false});

  factory QrPendiente.fromJson(Map<String, dynamic> json) => QrPendiente(
    codigo: json['codigo'] as String,
    confirmacion: json['confirmacion'] as String?,
    clave: json['clave'] as String?,
    esDevolucion: json['devolucion'] == true,
  );

  final String codigo;
  final String? confirmacion;

  /// La misma en cada reintento: así el servidor no la registra dos veces.
  final String? clave;

  /// Para avisar bien qué quedó registrado aunque la lista ya no esté en memoria.
  final bool esDevolucion;

  bool get esAceptacion => confirmacion != null && clave != null;

  Map<String, dynamic> toJson() => {
    'codigo': codigo,
    'confirmacion': ?confirmacion,
    'clave': ?clave,
    if (esDevolucion) 'devolucion': true,
  };
}
