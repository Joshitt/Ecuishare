/// El login falló por credenciales. RF-04: es el único resultado para contraseña errónea,
/// correo inexistente y dominio no registrado, para no revelar cuál falló.
class CredencialesIncorrectas implements Exception {
  const CredencialesIncorrectas();
}
