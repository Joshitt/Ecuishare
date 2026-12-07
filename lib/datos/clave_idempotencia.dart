import 'dart:math';

/// Identifica una escritura: reintentar con la misma no la aplica dos veces.
String nuevaClaveIdempotencia() {
  final azar = Random.secure();
  return 'app-${List.generate(16, (_) => azar.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
}
