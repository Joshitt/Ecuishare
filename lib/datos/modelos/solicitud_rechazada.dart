/// El servidor no admitió la solicitud; [mensaje] es su explicación.
class SolicitudRechazada implements Exception {
  const SolicitudRechazada(this.mensaje);

  final String mensaje;
}
