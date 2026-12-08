import '../modelos/ayuda.dart';
import '../modelos/perfil.dart';
import '../servicios/servicio_perfil.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioPerfil {
  /// Los datos de la cuenta con sesión (RF-07).
  Future<Perfil> miPerfil();
}

abstract class RepositorioDatosPersonales implements RepositorioPerfil {
  /// Cambia el teléfono; vacío lo quita (RF-07).
  Future<Perfil> guardarTelefono(String telefono);
}

abstract class RepositorioContrasena {
  /// Cambia la contraseña y cierra las demás sesiones (RF-07).
  Future<void> cambiarContrasena({required String actual, required String nueva});
}

abstract class RepositorioAyuda {
  /// Preguntas frecuentes y contacto de la institución.
  Future<Ayuda> ayuda();
}

class RepositorioPerfilApi implements RepositorioDatosPersonales, RepositorioContrasena, RepositorioAyuda {
  RepositorioPerfilApi(this._servicio, this._sesion);

  final ServicioPerfil _servicio;
  final RepositorioSesion _sesion;

  @override
  Future<Perfil> miPerfil() async => _perfil(await _sesion.conAcceso(_servicio.perfil));

  @override
  Future<Perfil> guardarTelefono(String telefono) async =>
      _perfil(await _sesion.conAcceso((token) => _servicio.guardarTelefono(token, telefono)));

  @override
  Future<void> cambiarContrasena({required String actual, required String nueva}) =>
      _sesion.conAcceso((token) => _servicio.cambiarContrasena(token, actual: actual, nueva: nueva));

  @override
  Future<Ayuda> ayuda() async => Ayuda.fromJson(await _sesion.conAcceso(_servicio.ayuda));

  Perfil _perfil(Map<String, dynamic> json) => Perfil.fromJson(json['usuario'] as Map<String, dynamic>);
}
