/// Dónde se guardan los tokens. RF-09: solo en almacenamiento cifrado del dispositivo,
/// nunca en `SharedPreferences` ni en logs. La implementación real llega en el paso 2c.
abstract interface class AlmacenTokens {
  Future<void> guardar({required String acceso, required String renovacion});
}
