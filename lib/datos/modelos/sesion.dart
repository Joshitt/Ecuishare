/// Sesión del usuario: tokens del login y nombre tomado del perfil.
/// El login no trae el nombre, por eso se arma con dos respuestas (RF-01, RF-06).
class Sesion {
  const Sesion({
    required this.nombre,
    required this.tokenAcceso,
    required this.tokenRenovacion,
  });

  /// [login] es la respuesta de `POST /auth/login` (viene envuelta en `data`);
  /// [perfil] es la de `GET /auth/perfil` (viene envuelta en `usuario`).
  factory Sesion.fromJson({
    required Map<String, dynamic> login,
    required Map<String, dynamic> perfil,
  }) {
    final tokens = login['data'] as Map<String, dynamic>;
    final usuario = perfil['usuario'] as Map<String, dynamic>;
    return Sesion(
      nombre: usuario['nombre'] as String,
      tokenAcceso: tokens['access_token'] as String,
      tokenRenovacion: tokens['refresh_token'] as String,
    );
  }

  final String nombre;
  final String tokenAcceso;
  final String tokenRenovacion;
}
