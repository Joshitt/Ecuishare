import '../servicios/servicio_recuperacion.dart';

abstract class RepositorioRecuperacion {
  /// Pide el enlace para restablecer la contraseña de [correo].
  Future<void> pedirEnlace(String correo);
}

class RepositorioRecuperacionApi implements RepositorioRecuperacion {
  RepositorioRecuperacionApi(this._servicio);

  final ServicioRecuperacion _servicio;

  @override
  Future<void> pedirEnlace(String correo) => _servicio.pedirEnlace(correo);
}
