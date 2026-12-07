/// Lo que el usuario escribe para crear su cuenta (RF-56).
class DatosRegistro {
  const DatosRegistro({
    required this.nombre,
    required this.apellidos,
    required this.correo,
    required this.contrasena,
    this.telefono = '',
  });

  final String nombre;
  final String apellidos;
  final String correo;
  final String contrasena;

  /// Opcional; vacío si no se escribió.
  final String telefono;
}
