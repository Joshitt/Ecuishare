import '../../nucleo/almacen_tokens.dart';
import '../modelos/sesion_vencida.dart';
import '../modelos/token_vencido.dart';
import '../servicios/servicio_autenticacion.dart';

/// Hace las peticiones con sesión y renueva el token de acceso cuando vence (RF-09).
class RepositorioSesion {
  RepositorioSesion(this._servicio, this._almacen);

  final ServicioAutenticacion _servicio;
  final AlmacenTokens _almacen;

  /// La renovación en curso: cada token de renovación sirve una sola vez,
  /// así que las peticiones que vencen a la vez esperan la misma.
  Future<String>? _renovacion;

  /// Ejecuta [peticion] con el token de acceso; si venció, renueva y la repite.
  Future<T> conAcceso<T>(Future<T> Function(String token) peticion) async {
    final token = await _almacen.leerAcceso();
    if (token == null) throw const SesionVencida();
    try {
      return await peticion(token);
    } on TokenVencido {
      return peticion(await (_renovacion ??= _renovar(token).whenComplete(() => _renovacion = null)));
    }
  }

  Future<String> _renovar(String vencido) async {
    // Si otra petición ya renovó mientras esta viajaba, basta con su token.
    final actual = await _almacen.leerAcceso();
    if (actual != null && actual != vencido) return actual;

    final guardado = await _almacen.leerRenovacion();
    final renovacion = guardado == null ? null : await _servicio.renovar(guardado);
    if (renovacion == null) {
      await _almacen.borrar();
      throw const SesionVencida();
    }
    final par = renovacion['data'] as Map<String, dynamic>;
    final acceso = par['access_token'] as String;
    await _almacen.guardar(acceso: acceso, renovacion: par['refresh_token'] as String);
    return acceso;
  }
}
