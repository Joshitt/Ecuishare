import '../../nucleo/almacen_tokens.dart';
import '../modelos/sesion.dart';
import '../servicios/servicio_autenticacion.dart';

abstract class RepositorioAutenticacion {
  Future<Sesion> iniciarSesion({required String correo, required String contrasena});
}

class RepositorioAutenticacionApi implements RepositorioAutenticacion {
  RepositorioAutenticacionApi(this._servicio, this._almacen);

  final ServicioAutenticacion _servicio;
  final AlmacenTokens _almacen;

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) async {
    final login = await _servicio.login(correo, contrasena);
    final perfil = await _servicio.perfil((login['data'] as Map<String, dynamic>)['access_token'] as String);
    final sesion = Sesion.fromJson(login: login, perfil: perfil);
    await _almacen.guardar(acceso: sesion.tokenAcceso, renovacion: sesion.tokenRenovacion);
    return sesion;
  }
}
