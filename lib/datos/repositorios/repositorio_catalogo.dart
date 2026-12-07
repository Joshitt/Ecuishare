import '../modelos/espacio.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/recurso.dart';
import '../servicios/servicio_catalogo.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioCatalogo {
  /// Espacios que se pueden pedir entre la recogida y la devolución: libres primero y
  /// después los que van por prioridad (RF-38, RF-92).
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion);
}

abstract class RepositorioRecursos {
  /// Equipo y material que se pueden pedir entre la recogida y la devolución (RF-38, RF-68, RF-92).
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion);
}

class RepositorioCatalogoApi implements RepositorioCatalogo, RepositorioRecursos {
  RepositorioCatalogoApi(this._servicio, this._sesion);

  final ServicioCatalogo _servicio;
  final RepositorioSesion _sesion;

  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async {
    final espacios = <Espacio>[];
    for (final articulo in await _catalogo(recogida, devolucion)) {
      if (articulo['tipo_categoria'] == 'espacio' && _solicitable(articulo)) {
        espacios.add(Espacio.fromJson(articulo));
      }
    }
    return [
      ...espacios.where((espacio) => !espacio.porPrioridad),
      ...espacios.where((espacio) => espacio.porPrioridad),
    ];
  }

  @override
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion) async {
    final recursos = <Recurso>[];
    for (final fila in await _catalogo(recogida, devolucion, agrupado: true)) {
      // Un servidor sin agrupación daría una tarjeta por artículo de cada área.
      if (fila['areas'] == null) throw const FuncionNoDisponible();
      if (fila['tipo_categoria'] != 'espacio' && _solicitable(fila)) recursos.add(Recurso.fromJson(fila));
    }
    return recursos;
  }

  /// Hay unidades libres o por prioridad (un servidor sin prioridad no manda ese dato).
  bool _solicitable(Map<String, dynamic> fila) =>
      (fila['libres'] as int) + (fila['por_prioridad'] as int? ?? 0) > 0;

  /// El servidor no filtra por tipo, así que se piden todas las páginas.
  Future<List<Map<String, dynamic>>> _catalogo(DateTime recogida, DateTime devolucion, {bool agrupado = false}) async {
    final filas = <Map<String, dynamic>>[];
    var pagina = 1;
    int ultima;
    do {
      final json = await _sesion.conAcceso(
        (token) => _servicio.articulos(token, desde: recogida, hasta: devolucion, pagina: pagina, agrupado: agrupado),
      );
      filas.addAll((json['data'] as List).cast<Map<String, dynamic>>());
      ultima = (json['meta'] as Map<String, dynamic>)['last_page'] as int;
      pagina++;
    } while (pagina <= ultima);
    // Un servidor sin el tipo no permite saber cuáles son espacios.
    if (filas.any((fila) => fila['tipo_categoria'] == null)) throw const FuncionNoDisponible();
    return filas;
  }
}
