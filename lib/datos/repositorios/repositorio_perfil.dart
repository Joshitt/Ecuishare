import '../modelos/perfil.dart';
import '../servicios/servicio_perfil.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioPerfil {
  /// Los datos de la cuenta con sesión (RF-07).
  Future<Perfil> miPerfil();
}

class RepositorioPerfilApi implements RepositorioPerfil {
  RepositorioPerfilApi(this._servicio, this._sesion);

  final ServicioPerfil _servicio;
  final RepositorioSesion _sesion;

  @override
  Future<Perfil> miPerfil() async {
    final json = await _sesion.conAcceso(_servicio.perfil);
    return Perfil.fromJson(json['usuario'] as Map<String, dynamic>);
  }
}
