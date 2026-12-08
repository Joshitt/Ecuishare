import 'package:flutter/foundation.dart';

import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/perfil.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_autenticacion.dart';
import '../../datos/repositorios/repositorio_eventos.dart';
import '../../datos/repositorios/repositorio_perfil.dart';
import '../../nucleo/textos.dart';

/// Estado de Perfil: la cuenta, sus conteos (RF-07) y el cierre de sesión (RF-08).
class PerfilVm extends ChangeNotifier {
  PerfilVm(this._repositorio, {this._perfil, this._eventos, this._contarAvisos, this._reloj = DateTime.now});

  final RepositorioAutenticacion _repositorio;
  final RepositorioPerfil? _perfil;
  final RepositorioEventos? _eventos;

  /// Avisos sin leer; llega con la bandeja de la historia #16. Sin ella no se muestra número.
  final Future<int> Function()? _contarAvisos;
  final DateTime Function() _reloj;

  Perfil? _cuenta;
  int? _eventosProximos;
  int? _avisosSinLeer;
  String? _mensajeFallo;
  bool _sesionVencida = false;
  bool _cargando = false;

  Perfil? get perfil => _cuenta;

  /// `null` mientras no se sepa.
  int? get eventosProximos => _eventosProximos;
  int? get avisosSinLeer => _avisosSinLeer;

  /// Por qué no se pudo cargar la cuenta; solo cuando no hay una que mostrar.
  String? get mensajeFallo => _mensajeFallo;
  bool get fallo => _mensajeFallo != null;
  bool get sesionVencida => _sesionVencida;

  /// Cerrando sesión.
  bool get cargando => _cargando;

  /// También sirve para "Reintentar" y para actualizar al volver a la pestaña.
  Future<void> cargar() async {
    final repositorio = _perfil;
    if (repositorio == null) return;
    _mensajeFallo = null;
    notifyListeners();
    try {
      _cuenta = await repositorio.miPerfil();
      await Future.wait([_contarEventos(), _contarSinLeer()]);
    } on SesionVencida {
      _sesionVencida = true;
    } on FuncionNoDisponible {
      if (_cuenta == null) _mensajeFallo = TextosApp.funcionNoDisponible;
    } on Object {
      if (_cuenta == null) _mensajeFallo = TextosApp.errorConexion;
    }
    notifyListeners();
  }

  // Un conteo que falla no impide ver la cuenta.
  Future<void> _contarEventos() async {
    try {
      final eventos = await _eventos?.misEventos();
      final ahora = _reloj();
      _eventosProximos = eventos?.where((e) => !e.yaPaso(ahora)).length;
    } on Object {
      _eventosProximos = null;
    }
  }

  Future<void> _contarSinLeer() async {
    try {
      _avisosSinLeer = await _contarAvisos?.call();
    } on Object {
      _avisosSinLeer = null;
    }
  }

  /// Queda en carga al terminar: la pantalla se abandona enseguida.
  Future<void> cerrarSesion() async {
    _cargando = true;
    notifyListeners();
    await _repositorio.cerrarSesion();
  }
}
