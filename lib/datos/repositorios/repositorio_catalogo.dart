import '../modelos/espacio.dart';
import '../modelos/funcion_no_disponible.dart';
import '../servicios/servicio_catalogo.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioCatalogo {
  /// Espacios libres entre la recogida y la devolución (RF-38).
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion);
}

class RepositorioCatalogoApi implements RepositorioCatalogo {
  RepositorioCatalogoApi(this._servicio, this._sesion);

  final ServicioCatalogo _servicio;
  final RepositorioSesion _sesion;

  /// El servidor no filtra por tipo, así que se piden todas las páginas.
  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async {
    final espacios = <Espacio>[];
    var pagina = 1;
    int ultima;
    do {
      final json = await _sesion.conAcceso(
        (token) => _servicio.articulos(token, desde: recogida, hasta: devolucion, pagina: pagina),
      );
      for (final articulo in (json['data'] as List).cast<Map<String, dynamic>>()) {
        // Un servidor sin el tipo no permite saber cuáles son espacios.
        if (articulo['tipo_categoria'] == null) throw const FuncionNoDisponible();
        if (articulo['tipo_categoria'] == 'espacio' && (articulo['libres'] as int) > 0) {
          espacios.add(Espacio.fromJson(articulo));
        }
      }
      ultima = (json['meta'] as Map<String, dynamic>)['last_page'] as int;
      pagina++;
    } while (pagina <= ultima);
    return espacios;
  }
}
