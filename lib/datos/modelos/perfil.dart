/// Datos de la cuenta que se muestran en Perfil (RF-07).
class Perfil {
  const Perfil({required this.nombre, required this.apellidos, required this.correo, this.telefono = ''});

  /// [json] es el objeto `usuario` de `GET /auth/perfil`.
  factory Perfil.fromJson(Map<String, dynamic> json) => Perfil(
        nombre: json['nombre'] as String,
        apellidos: json['apellidos'] as String? ?? '',
        correo: json['email'] as String,
        telefono: json['telefono'] as String? ?? '',
      );

  final String nombre;
  final String apellidos;
  final String correo;
  final String telefono;

  String get nombreCompleto => '$nombre $apellidos'.trim();

  /// Del nombre y del primer apellido, para el avatar.
  String get iniciales =>
      [nombre, apellidos].map((p) => p.trim()).where((p) => p.isNotEmpty).map((p) => p[0].toUpperCase()).join();
}
