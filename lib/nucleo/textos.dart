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

  // Navegación inferior
  static const misEventos = 'Mis eventos';
  static const recursos = 'Recursos';
  static const qr = 'QR';

  // Mis eventos vacío (Movil.txt)
  static const sinEventosTitulo = '¡Aún no tienes eventos!';
  static const sinEventosMensaje = 'Crea tu primer evento presionando el botón de abajo';

  // Vitrina de estilos (pantalla de desarrollo)
  static const tituloVitrina = 'Vitrina de estilos';
}
