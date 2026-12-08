/// Espacios, radios y tamaños estándar. Usa estos valores en lugar de números
/// sueltos para que toda la app tenga el mismo ritmo visual.
abstract final class Dimensiones {
  // Espaciado (márgenes y separaciones)
  static const espacioXs = 4.0;
  static const espacioS = 8.0;
  static const espacioM = 16.0;
  static const espacioL = 24.0;
  static const espacioXl = 32.0;

  /// Margen lateral de las pantallas de acceso (Movil.txt).
  static const margenAcceso = 20.0;

  /// Lo que debe quedar visible bajo un campo del inicio de sesión: enlace y botón.
  static const visibleBajoCampo = 140.0;

  // Bordes redondeados
  static const radioS = 8.0;
  static const radioM = 12.0;
  static const radioL = 16.0;
  static const radioXl = 24.0;

  // Controles
  static const alturaBoton = 48.0;
  static const alturaBotonAmplio = 52.0;
  static const grosorBorde = 1.0;
  static const alturaCampo = 56.0;

  /// Recuadro con el día y el mes de un evento.
  static const bloqueFecha = 56.0;

  /// Recuadro con el icono de un recurso del catálogo.
  static const bloqueIcono = 56.0;

  // Visor de QR (Movil.txt)
  static const radioVisor = 28.0;
  static const proporcionMarco = 0.65;
  static const grosorMarco = 4.0;
  static const puntoIndicador = 8.0;
  static const botonLinterna = 44.0;

  /// Cuadro con el icono de la marca, junto al logotipo.
  static const cuadroMarca = 48.0;

  // Perfil
  static const avatar = 64.0;
  static const radioMenu = 20.0;
  static const alturaOpcion = 56.0;
  static const cuadroOpcion = 36.0;
  static const insignia = 20.0;

  // Iconos
  static const iconoS = 16.0;
  static const iconoM = 20.0;
  static const iconoL = 24.0;
  static const iconoIlustracion = 64.0;
  static const iconoXl = 36.0;

  /// Recuadro del icono de un aviso (Movil.txt).
  static const iconoAviso = 40.0;

  // Ilustración de Mis eventos vacío (Movil.txt)
  static const ilustracionTarjeta = 88.0;
  static const radioIlustracion = 20.0;
  static const radioInsignia = 14.0;

  /// A cuánto del final de una lista se piden más elementos.
  static const margenParaCargarMas = 300.0;

  /// Ancho máximo del contenido en tabletas.
  static const anchoMaximo = 600.0;
}
