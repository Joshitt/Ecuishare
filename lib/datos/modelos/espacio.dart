/// Un espacio del catálogo que se puede pedir para un evento (RF-37, RF-38).
class Espacio {
  const Espacio({
    required this.id,
    required this.nombre,
    this.area = '',
    this.categoriaId = 0,
    this.porPrioridad = false,
    this.fotoUrl,
  });

  /// [json] es un elemento de `data` de `GET /articulos`.
  factory Espacio.fromJson(Map<String, dynamic> json) => Espacio(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        area: json['area'] as String? ?? '',
        categoriaId: json['categoria_id'] as int? ?? 0,
        porPrioridad: json['libres'] == 0,
        fotoUrl: json['foto_url'] as String?,
      );

  final int id;
  final String nombre;

  /// Área que lo administra.
  final String area;

  /// La pide el servidor al registrar la solicitud.
  final int categoriaId;

  /// No está libre: lo tiene alguien de nivel inferior (RN-12).
  final bool porPrioridad;

  /// Dirección de su foto en la API; `null` si no tiene.
  final String? fotoUrl;
}
