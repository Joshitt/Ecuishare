/// Textos fijos de la app. Centralizarlos evita mensajes distintos para lo
/// mismo y facilita corregir redacción u ortografía en un solo lugar.
abstract final class TextosApp {
  static const nombreApp = 'Ecuishare';

  // Generales
  static const reintentar = 'Reintentar';
  static const aceptar = 'Aceptar';
  static const cancelar = 'Cancelar';
  static const cargando = 'Cargando…';
  static const entorno = 'Entorno';

  // Prueba de conexión (pantalla de desarrollo)
  static const probarConexion = 'Probar conexión con el servidor';
  static const conectado = 'Conectado al servidor';
  static const sinConexionServidor = 'No se pudo conectar al servidor';
  static const ayudaConexionLocal =
      'En local: levanta el backend y ejecuta "adb reverse tcp:8086 tcp:8086".';

  // Inicio de sesión (RF-04: un solo mensaje, sin revelar qué dato falló)
  static const correo = 'Correo';
  static const contrasena = 'Contraseña';
  static const iniciarSesion = 'Iniciar sesión';
  static const credencialesIncorrectas = 'Correo o contraseña incorrectos';
  static const demasiadosIntentos = 'Demasiados intentos. Inténtalo de nuevo en un momento.';
  static const errorConexion = 'No se pudo conectar. Revisa tu conexión e inténtalo de nuevo';

  // Navegación inferior
  static const misEventos = 'Mis eventos';
  static const recursos = 'Recursos';
  static const qr = 'QR';

  // Mis eventos (RF-06: el saludo lleva el nombre en mayúsculas)
  static String saludo(String nombre) => '¡HOLA, ${nombre.toUpperCase()}!';

  // Mis eventos vacío (Movil.txt)
  static const sinEventosTitulo = '¡Aún no tienes eventos!';
  static const sinEventosMensaje = 'Crea tu primer evento presionando el botón de abajo';

  // Perfil (RF-08)
  static const perfil = 'Perfil';
  static const cerrarSesion = 'Cerrar sesión';
  static const confirmarCierreSesion = '¿Seguro que quieres cerrar sesión?';

  // Vitrina de estilos (pantalla de desarrollo)
  static const tituloVitrina = 'Vitrina de estilos';
}
