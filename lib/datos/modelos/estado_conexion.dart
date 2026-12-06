/// Resultado de probar la conexión con el servidor.
class EstadoConexion {
  const EstadoConexion({required this.conectado, required this.detalle});

  final bool conectado;

  /// Texto corto para mostrar al desarrollador (código HTTP o causa del fallo).
  final String detalle;
}
