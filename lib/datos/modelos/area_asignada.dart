/// Las unidades de un recurso pedido que pone un área (RF-39).
class AreaAsignada {
  const AreaAsignada({required this.nombre, required this.cantidad});

  factory AreaAsignada.fromJson(Map<String, dynamic> json) =>
      AreaAsignada(nombre: json['nombre'] as String, cantidad: json['cantidad'] as int);

  final String nombre;
  final int cantidad;
}
