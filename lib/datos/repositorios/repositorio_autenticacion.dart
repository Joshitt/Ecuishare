import '../../nucleo/almacen_tokens.dart';
import '../modelos/sesion.dart';
import '../servicios/servicio_autenticacion.dart';

abstract class RepositorioAutenticacion {
  Future<Sesion> iniciarSesion({required String correo, required String contrasena});

  /// La sesión guardada, o `null` si hay que pedir la contraseña (RF-09).
  Future<Sesion?> recuperarSesion();

  /// Invalida la sesión en el servidor y borra los tokens del teléfono (RF-08).
  Future<void> cerrarSesion();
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

  @override
  Future<Sesion?> recuperarSesion() async {
    final token = await _almacen.leerRenovacion();
    if (token == null) return null;
    final renovacion = await _servicio.renovar(token);
    if (renovacion == null) {
      await _almacen.borrar();
      return null;
    }
    final par = renovacion['data'] as Map<String, dynamic>;
    final acceso = par['access_token'] as String;
    // Se guarda antes de pedir el perfil: el token anterior ya se gastó al renovar,
    // y un corte de red aquí dejaría al usuario sin sesión.
    await _almacen.guardar(acceso: acceso, renovacion: par['refresh_token'] as String);
    final perfil = await _servicio.perfil(acceso);
    return Sesion.fromJson(login: renovacion, perfil: perfil);
  }

  @override
  Future<void> cerrarSesion() async {
    final token = await _almacen.leerRenovacion();
    try {
      if (token != null) await _servicio.cerrar(token);
    } on Object {
      // Sin red se cierra igual: nadie debe poder usar la cuenta en este teléfono.
    }
    await _almacen.borrar();
  }
}
