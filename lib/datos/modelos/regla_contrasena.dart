/// RF-56 y RF-05.3: de 8 a 20 caracteres, con una letra y un número.
abstract final class ReglaContrasena {
  static const maximo = 20;

  static final _formato = RegExp(r'^(?=.*\p{L})(?=.*\d).{8,20}$', unicode: true);

  static bool cumple(String contrasena) => _formato.hasMatch(contrasena);
}
