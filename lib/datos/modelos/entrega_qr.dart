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

/// En qué estado anotó el encargado lo que se devuelve (RF-19).
enum CondicionDevolucion { bien, danado, noDevuelto }

/// Un renglón de lo que está por devolverse. Un artículo repite renglón por cada condición.
class ArticuloDevolucion {
  const ArticuloDevolucion({required this.nombre, required this.cantidad, required this.condicion, this.nota});

  factory ArticuloDevolucion.fromJson(Map<String, dynamic> json) => ArticuloDevolucion(
    nombre: json['nombre'] as String,
    cantidad: json['cantidad'] as int,
    condicion: switch (json['condicion']) {
      'ok' => CondicionDevolucion.bien,
      'danado' => CondicionDevolucion.danado,
      'no_devuelto' => CondicionDevolucion.noDevuelto,
      final otra => throw FormatException('Condición desconocida: $otra'),
    },
    nota: json['nota'] as String?,
  );

  final String nombre;
  final int cantidad;
  final CondicionDevolucion condicion;
  final String? nota;
}

/// Lo que el servidor dice de un QR vigente (`POST /qr/validar`).
class EntregaQr {
  const EntregaQr({
    required this.confirmacion,
    this.articulos = const [],
    this.devueltos = const [],
    this.esDevolucion = false,
  });

  factory EntregaQr.fromJson(Map<String, dynamic> json) {
    final esDevolucion = json['tipo'] == 'devolucion';
    final renglones = (json['articulos'] as List).cast<Map<String, dynamic>>();
    return EntregaQr(
      esDevolucion: esDevolucion,
      // Los renglones de una entrega y de una devolución tienen distinta forma.
      articulos: esDevolucion ? const [] : renglones.map(ArticuloEntrega.fromJson).toList(),
      devueltos: esDevolucion ? renglones.map(ArticuloDevolucion.fromJson).toList() : const [],
      confirmacion: json['confirmacion'] as String,
    );
  }

  /// Lo que se recibe; vacío en una devolución.
  final List<ArticuloEntrega> articulos;

  /// Lo que se devuelve; vacío en una entrega.
  final List<ArticuloDevolucion> devueltos;

  /// Firma del servidor que prueba que se revisó la lista; va con la aceptación.
  final String confirmacion;

  final bool esDevolucion;
}
