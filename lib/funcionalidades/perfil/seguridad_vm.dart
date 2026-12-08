import 'package:flutter/foundation.dart';

import '../../datos/modelos/contrasena_actual_incorrecta.dart';
import '../../datos/modelos/demasiados_intentos.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/regla_contrasena.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_perfil.dart';
import '../../nucleo/textos.dart';

/// Estado de "Seguridad y contraseña" (RF-07).
class SeguridadVm extends ChangeNotifier {
  SeguridadVm(this._repositorio);

  final RepositorioContrasena _repositorio;

  String _actual = '';
  String _nueva = '';
  String _confirmacion = '';
  String? _errorActual;
  String? _mensajeError;
  bool _cargando = false;
  bool _cambiada = false;
  bool _sesionVencida = false;

  String? get errorActual => _errorActual;
  String? get errorNueva => _nueva.isEmpty || ReglaContrasena.cumple(_nueva) ? null : TextosApp.errorContrasena;
  String? get errorConfirmacion => _confirmacion.isEmpty || _confirmacion == _nueva ? null : TextosApp.errorConfirmacion;
  String? get mensajeError => _mensajeError;
  bool get cargando => _cargando;
  bool get cambiada => _cambiada;
  bool get sesionVencida => _sesionVencida;

  bool get puedeEnviar =>
      !_cargando && _actual.isNotEmpty && ReglaContrasena.cumple(_nueva) && _confirmacion == _nueva;

  void cambiarActual(String valor) {
    _actual = valor;
    _errorActual = null;
    _mensajeError = null;
    notifyListeners();
  }

  void cambiarNueva(String valor) {
    _nueva = valor;
    _mensajeError = null;
    notifyListeners();
  }

  void cambiarConfirmacion(String valor) {
    _confirmacion = valor;
    notifyListeners();
  }

  Future<void> enviar() async {
    _cargando = true;
    _mensajeError = null;
    notifyListeners();
    try {
      await _repositorio.cambiarContrasena(actual: _actual, nueva: _nueva);
      _cambiada = true;
    } on ContrasenaActualIncorrecta {
      _errorActual = TextosApp.errorContrasenaActual;
    } on DemasiadosIntentos {
      _mensajeError = TextosApp.demasiadosIntentos;
    } on SesionVencida {
      _sesionVencida = true;
    } on FuncionNoDisponible {
      _mensajeError = TextosApp.funcionNoDisponible;
    } on Object {
      _mensajeError = TextosApp.errorConexion;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
