/// Dónde se guardan los tokens. RF-09: solo en almacenamiento cifrado del dispositivo,
/// nunca en `SharedPreferences` ni en logs.
abstract interface class AlmacenTokens {
  Future<void> guardar({required String acceso, required String renovacion});

  /// El token de acceso guardado, o `null` si no hay sesión.
  Future<String?> leerAcceso();

  /// El token de renovación guardado, o `null` si no hay sesión.
  Future<String?> leerRenovacion();

  Future<void> borrar();
}
