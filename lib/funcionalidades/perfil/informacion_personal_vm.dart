import 'package:flutter/foundation.dart';

import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/perfil.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_perfil.dart';
import '../../nucleo/textos.dart';
import 'estado_carga.dart';

/// Estado de "Información personal": se ve la cuenta y solo se edita el teléfono (RF-07).
class InformacionPersonalVm extends ChangeNotifier {
  InformacionPersonalVm(this._repositorio);

  final RepositorioDatosPersonales _repositorio;

  EstadoCarga _estado = EstadoCarga.cargando;
  Perfil? _perfil;
  String _telefono = '';
  bool _guardando = false;
  String? _mensajeError;

  EstadoCarga get estado => _estado;
  Perfil? get perfil => _perfil;
  bool get guardando => _guardando;
  String? get mensajeError => _mensajeError;
  bool get puedeGuardar => !_guardando && _perfil != null && _telefono.trim() != _perfil!.telefono;

  Future<void> cargar() async {
    _estado = EstadoCarga.cargando;
    notifyListeners();
    try {
      _perfil = await _repositorio.miPerfil();
      _telefono = _perfil!.telefono;
      _estado = EstadoCarga.listo;
    } on SesionVencida {
      _estado = EstadoCarga.sesionVencida;
    } on FuncionNoDisponible {
      _estado = EstadoCarga.noDisponible;
    } on Object {
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  void cambiarTelefono(String valor) {
    _telefono = valor;
    _mensajeError = null;
    notifyListeners();
  }

  /// `true` si quedó guardado.
  Future<bool> guardar() async {
    _guardando = true;
    _mensajeError = null;
    notifyListeners();
    try {
      _perfil = await _repositorio.guardarTelefono(_telefono.trim());
      return true;
    } on SesionVencida {
      _estado = EstadoCarga.sesionVencida;
    } on FuncionNoDisponible {
      _mensajeError = TextosApp.funcionNoDisponible;
    } on Object {
      _mensajeError = TextosApp.errorConexion;
    } finally {
      _guardando = false;
      notifyListeners();
    }
    return false;
  }
}
