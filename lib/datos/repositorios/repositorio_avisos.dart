import '../modelos/aviso.dart';
import '../servicios/servicio_avisos.dart';
import 'repositorio_sesion.dart';

/// Los avisos y cuántos quedan sin leer en total, no solo entre los que llegaron.
typedef Bandeja = ({List<Aviso> avisos, int sinLeer});

abstract class RepositorioAvisos {
  /// Mis avisos más recientes (RF-82).
  Future<Bandeja> avisos();

  /// Los más antiguos, a partir de la página 2; vacía cuando ya no quedan.
  Future<List<Aviso>> anteriores(int pagina);

  Future<void> marcarLeido(int id);

  Future<void> marcarTodos();
}

class RepositorioAvisosApi implements RepositorioAvisos {
  RepositorioAvisosApi(this._servicio, this._sesion);

  final ServicioAvisos _servicio;
  final RepositorioSesion _sesion;

  @override
  Future<Bandeja> avisos() async {
    final json = await _sesion.conAcceso(_servicio.notificaciones);
    return (avisos: _convertir(json), sinLeer: json['sin_leer'] as int);
  }

  @override
  Future<List<Aviso>> anteriores(int pagina) async =>
      _convertir(await _sesion.conAcceso((token) => _servicio.notificaciones(token, pagina: pagina)));

  List<Aviso> _convertir(Map<String, dynamic> json) =>
      (json['data'] as List).cast<Map<String, dynamic>>().map(Aviso.fromJson).toList();

  @override
  Future<void> marcarLeido(int id) => _sesion.conAcceso((token) => _servicio.leer(token, id));

  @override
  Future<void> marcarTodos() => _sesion.conAcceso(_servicio.leerTodas);
}
