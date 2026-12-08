import '../modelos/estado_conexion.dart';
import '../servicios/servicio_conexion.dart';

abstract class RepositorioConexion {
  Future<EstadoConexion> comprobar();
}

class RepositorioConexionApi implements RepositorioConexion {
  RepositorioConexionApi(this._servicio);

  final ServicioConexion _servicio;

  @override
  Future<EstadoConexion> comprobar() async {
    try {
      final codigo = await _servicio.codigoDeLaApi();
      // Sin token, una API sana responde 401; 200 también cuenta como conectado.
      if (codigo == 401 || codigo == 200) {
        return EstadoConexion(conectado: true, detalle: 'HTTP $codigo');
      }
      return EstadoConexion(conectado: false, detalle: 'Respuesta inesperada: HTTP $codigo');
    } on Object catch (e) {
      return EstadoConexion(conectado: false, detalle: e.runtimeType.toString());
    }
  }
}
