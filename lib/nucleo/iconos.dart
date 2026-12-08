import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// ★ ÚNICO lugar de iconos de la app (Font Awesome, igual que la web).
///
/// Cada icono se nombra por lo que significa en la app, no por su dibujo.
/// Para cambiar un icono en toda la app, cambia solo esta línea.
/// En las pantallas: `FaIcon(IconosApp.catalogo)`.
abstract final class IconosApp {
  // Marca: el mismo que la web, junto al logotipo y como icono de la app
  static const marca = FontAwesomeIcons.shareNodes;

  // Navegación principal
  static const menu = FontAwesomeIcons.bars;
  static const misEventos = FontAwesomeIcons.calendarDays;
  static const catalogo = FontAwesomeIcons.boxesStacked;
  static const escanearQr = FontAwesomeIcons.qrcode;
  static const notificaciones = FontAwesomeIcons.bell;
  static const perfil = FontAwesomeIcons.user;
  static const ayuda = FontAwesomeIcons.circleQuestion;
  static const copiar = FontAwesomeIcons.copy;
  static const telefono = FontAwesomeIcons.phone;
  static const cerrarSesion = FontAwesomeIcons.arrowRightFromBracket;

  // Recursos del catálogo
  static const equipo = FontAwesomeIcons.laptop;
  static const material = FontAwesomeIcons.boxOpen;
  static const quitar = FontAwesomeIcons.minus;
  static const prioridad = FontAwesomeIcons.anglesUp;

  // Datos de un evento
  static const horario = FontAwesomeIcons.clock;
  static const lugar = FontAwesomeIcons.locationDot;
  static const verDetalle = FontAwesomeIcons.chevronRight;

  // Acciones
  static const volver = FontAwesomeIcons.arrowLeft;
  static const agregar = FontAwesomeIcons.plus;
  static const nuevoEvento = FontAwesomeIcons.calendarPlus;
  static const buscar = FontAwesomeIcons.magnifyingGlass;
  static const filtros = FontAwesomeIcons.sliders;
  static const cerrar = FontAwesomeIcons.xmark;
  static const reintentar = FontAwesomeIcons.rotateRight;
  static const lista = FontAwesomeIcons.listUl;

  // Escáner de QR
  static const linterna = FontAwesomeIcons.bolt;

  // Formularios
  static const correo = FontAwesomeIcons.envelope;
  static const contrasena = FontAwesomeIcons.lock;
  static const mostrar = FontAwesomeIcons.eye;
  static const ocultar = FontAwesomeIcons.eyeSlash;

  // Estados y avisos
  static const exito = FontAwesomeIcons.circleCheck;
  static const error = FontAwesomeIcons.circleExclamation;
  static const advertencia = FontAwesomeIcons.triangleExclamation;
  static const sinConexion = FontAwesomeIcons.wifi;
  static const servidor = FontAwesomeIcons.server;
}
