/// Dónde espera la única operación de QR que no se pudo enviar (RNF-14).
/// Lleva el código del QR: solo en almacenamiento cifrado, nunca en logs.
abstract interface class AlmacenPendiente {
  Future<void> guardarPendiente(String valor);

  Future<String?> leerPendiente();

  Future<void> borrarPendiente();
}
