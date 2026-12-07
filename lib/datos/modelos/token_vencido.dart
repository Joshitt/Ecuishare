/// El servidor rechazó el token de acceso (401); dura 15 minutos y se puede renovar.
class TokenVencido implements Exception {
  const TokenVencido();
}
