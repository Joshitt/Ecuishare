/// La cuenta existe y la contraseña es correcta, pero aún no puede entrar:
/// correo sin verificar o cuenta en revisión (a la espera de que le asignen su nivel).
class CuentaNoActiva implements Exception {
  const CuentaNoActiva(this.mensaje);

  /// Texto del servidor, ya redactado para el usuario.
  final String mensaje;
}
