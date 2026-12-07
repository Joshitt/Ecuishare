/// La institución del correo no tiene el servicio activo.
class InstitucionSinServicio implements Exception {
  const InstitucionSinServicio(this.mensaje);

  /// Texto del servidor, ya redactado para el usuario.
  final String mensaje;
}
