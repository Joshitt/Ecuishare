enum TipoRecurso { equipo, material }

/// Un área con unidades libres de un recurso.
class AreaRecurso {
  const AreaRecurso({required this.id, required this.nombre, required this.libres});

  factory AreaRecurso.fromJson(Map<String, dynamic> json) =>
      AreaRecurso(id: json['id'] as int, nombre: json['nombre'] as String? ?? '', libres: json['libres'] as int);

  final int id;
  final String nombre;
  final int libres;
}

/// Equipo o material que se puede pedir para un evento (RF-38). Lo que va por
/// cantidad es un recurso por nombre; lo demás, una unidad concreta (RF-68).
class Recurso {
  const Recurso({
    required this.id,
    required this.nombre,
    required this.categoriaId,
    required this.porCantidad,
    required this.libres,
    this.porPrioridad = 0,
    this.categoria = '',
    this.tipo = TipoRecurso.equipo,
    this.numeroInventario = '',
    this.numerosInventario = const [],
    this.caracteristicas = '',
    this.areas = const [],
    this.fotoUrl,
  });

  /// [json] es un elemento de `data` de `GET /articulos?agrupado=1`.
  factory Recurso.fromJson(Map<String, dynamic> json) => Recurso(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        categoriaId: json['categoria_id'] as int,
        categoria: json['categoria'] as String? ?? '',
        tipo: json['tipo_categoria'] == 'material' ? TipoRecurso.material : TipoRecurso.equipo,
        porCantidad: json['tipo'] == 'homogenea',
        libres: json['libres'] as int,
        porPrioridad: json['por_prioridad'] as int? ?? 0,
        numeroInventario: json['numero_inventario'] as String? ?? '',
        numerosInventario: List.unmodifiable((json['numeros_inventario'] as List? ?? const []).cast<String>()),
        caracteristicas: json['caracteristicas'] as String? ?? '',
        fotoUrl: json['foto_url'] as String?,
        areas: List.unmodifiable((json['areas'] as List).cast<Map<String, dynamic>>().map(AreaRecurso.fromJson)),
      );

  final int id;
  final String nombre;
  final int categoriaId;
  final String categoria;
  final TipoRecurso tipo;
  final bool porCantidad;

  /// Unidades libres en el intervalo, sumadas de todas las áreas.
  final int libres;

  /// Unidades que tiene alguien de nivel inferior y se pueden pedir por prioridad (RF-64).
  final int porPrioridad;

  /// Cuántas se pueden pedir en total.
  int get solicitables => libres + porPrioridad;

  final String numeroInventario;

  /// Los de los artículos de un recurso por cantidad; no se muestran, sirven para buscar (RF-38.4).
  final List<String> numerosInventario;

  final String caracteristicas;
  final List<AreaRecurso> areas;

  /// Dirección de su foto en la API; `null` si no tiene.
  final String? fotoUrl;

  /// El mismo recurso cuando ya no le queda ninguna unidad que pedir.
  Recurso sinLibres() => Recurso(
        id: id,
        nombre: nombre,
        categoriaId: categoriaId,
        categoria: categoria,
        tipo: tipo,
        porCantidad: porCantidad,
        libres: 0,
        numeroInventario: numeroInventario,
        numerosInventario: numerosInventario,
        caracteristicas: caracteristicas,
        areas: areas,
        fotoUrl: fotoUrl,
      );

  /// Identifica al recurso entre una consulta del catálogo y otra.
  String get clave => porCantidad ? '$categoriaId|${nombre.toLowerCase()}' : '#$id';
}
