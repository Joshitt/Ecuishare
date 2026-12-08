/// El servidor limitó los intentos de login (HTTP 429, RF-04.3).
class DemasiadosIntentos implements Exception {
  const DemasiadosIntentos({this.espera});

  /// Tiempo que indica el servidor en `Retry-After`; `null` si no lo envió.
  final Duration? espera;
}
