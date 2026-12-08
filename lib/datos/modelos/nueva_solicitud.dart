import 'espacio.dart';
import 'fecha_servidor.dart';
import 'recurso.dart';

/// Un recurso elegido y cuántas unidades se piden.
class Eleccion {
  const Eleccion(this.recurso, this.cantidad, {this.aceptada});

  final Recurso recurso;
  final int cantidad;

  /// Con cuántas se continúa cuando no alcanza (RF-67); `null` es todo lo pedido.
  final int? aceptada;

  /// Pide más de lo libre: hay que quitárselo a alguien de nivel inferior (RF-64).
  bool get porPrioridad => cantidad > recurso.libres && recurso.porPrioridad > 0;

  /// Por cantidad se pide por nombre y el servidor reparte entre áreas.
  Map<String, dynamic> toJson() => {
        'categoria_id': recurso.categoriaId,
        if (recurso.porCantidad) 'nombre': recurso.nombre else 'articulo_id': recurso.id,
        'cantidad': cantidad,
        'cantidad_aceptada': ?aceptada,
        // Sin esto el servidor no desplaza a nadie.
        if (porPrioridad) 'por_prioridad': true,
      };
}

/// El evento completo que se envía a aprobación (RF-59).
class NuevaSolicitud {
  const NuevaSolicitud({
    required this.nombre,
    required this.objetivo,
    required this.justificacion,
    required this.inicio,
    required this.fin,
    required this.recogida,
    required this.devolucion,
    required this.espacio,
    required this.elegidos,
  });

  final String nombre;
  final String objetivo;
  final String justificacion;
  final DateTime inicio;
  final DateTime fin;
  final DateTime recogida;
  final DateTime devolucion;
  final Espacio espacio;
  final List<Eleccion> elegidos;

  /// Al enviarla se le quita algo a otra persona.
  bool get quitaUnidades => espacio.porPrioridad || elegidos.any((eleccion) => eleccion.porPrioridad);

  /// Cuerpo de `POST /solicitudes`. El espacio es un renglón más.
  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'objetivo': objetivo,
        'justificacion': justificacion,
        'lugar': espacio.nombre,
        'fecha_inicio': fechaServidor(inicio),
        'fecha_fin': fechaServidor(fin),
        ...toJsonReparto(),
      };

  /// Cuerpo de `POST /solicitudes/reparto`: solo lo que decide de qué área sale cada cosa (RF-39).
  Map<String, dynamic> toJsonReparto() => {
        'fecha_recogida': fechaServidor(recogida),
        'fecha_devolucion': fechaServidor(devolucion),
        'renglones': [
          {
            'categoria_id': espacio.categoriaId,
            'articulo_id': espacio.id,
            'cantidad': 1,
            if (espacio.porPrioridad) 'por_prioridad': true,
          },
          for (final eleccion in elegidos) eleccion.toJson(),
        ],
      };
}
