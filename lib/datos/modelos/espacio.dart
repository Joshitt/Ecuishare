/// Un espacio del catálogo que se puede pedir para un evento (RF-37, RF-38).
class Espacio {
  const Espacio({required this.id, required this.nombre, this.area = ''});

  /// [json] es un elemento de `data` de `GET /articulos`.
  factory Espacio.fromJson(Map<String, dynamic> json) => Espacio(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        area: json['area'] as String? ?? '',
      );

  final int id;
  final String nombre;

  /// Área que lo administra.
  final String area;
}
