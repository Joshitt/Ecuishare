/// El servidor exige `aaaa-mm-ddThh:mm:ssZ`, sin fracciones de segundo.
String fechaServidor(DateTime fecha) => '${fecha.toUtc().toIso8601String().substring(0, 19)}Z';
