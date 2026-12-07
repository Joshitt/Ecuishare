/// Una operación de QR que espera conexión (RNF-14): validar el [codigo] o,
/// si ya se confirmó la lista, aceptar la entrega.
class QrPendiente {
  const QrPendiente({required this.codigo, this.confirmacion, this.clave});

  factory QrPendiente.fromJson(Map<String, dynamic> json) => QrPendiente(
    codigo: json['codigo'] as String,
    confirmacion: json['confirmacion'] as String?,
    clave: json['clave'] as String?,
  );

  final String codigo;
  final String? confirmacion;

  /// La misma en cada reintento: así el servidor no registra la entrega dos veces.
  final String? clave;

  bool get esAceptacion => confirmacion != null && clave != null;

  Map<String, dynamic> toJson() => {'codigo': codigo, 'confirmacion': ?confirmacion, 'clave': ?clave};
}
