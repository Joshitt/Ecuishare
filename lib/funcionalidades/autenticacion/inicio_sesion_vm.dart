import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../datos/modelos/credenciales_incorrectas.dart';
import '../../datos/modelos/cuenta_no_activa.dart';
import '../../datos/modelos/demasiados_intentos.dart';
import '../../datos/modelos/sesion.dart';
import '../../datos/repositorios/repositorio_autenticacion.dart';
import '../../nucleo/textos.dart';

/// Estado de la pantalla de inicio de sesión (RF-01).
class InicioSesionVm extends ChangeNotifier {
  InicioSesionVm(this._repositorio);

  final RepositorioAutenticacion _repositorio;

  // Formato mínimo: algo@dominio.ext. El servidor valida el correo de verdad.
  static final _formatoCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String _correo = '';
  String _contrasena = '';
  Sesion? _sesion;
  String? _mensajeError;
  bool _cargando = false;

  /// Mientras es `true` la vista muestra el indicador de carga y bloquea los campos.
  bool get cargando => _cargando;

  /// Mensaje para mostrar en la pantalla; `null` si no hay error.
  String? get mensajeError => _mensajeError;

  /// RF-04: el rechazo marca los dos campos, sin decir cuál falló.
  bool get credencialesRechazadas => _mensajeError == TextosApp.credencialesIncorrectas;

  String? _errorCorreo;

  /// Aviso de formato bajo el correo; `null` si no hay.
  String? get errorCorreo => _errorCorreo;

  /// Se avisa al salir del campo, no mientras se escribe. Vacío no se señala.
  void salirDelCorreo() {
    if (_correo.isEmpty || _formatoCorreo.hasMatch(_correo)) return;
    _errorCorreo = TextosApp.errorCorreo;
    notifyListeners();
  }

  /// `null` hasta que el inicio de sesión tenga éxito; la vista navega al verla.
  Sesion? get sesion => _sesion;

  /// El botón "Iniciar sesión" se habilita solo con correo válido y contraseña escrita.
  bool get puedeEnviar => !_cargando && !_bloqueado && _formatoCorreo.hasMatch(_correo) && _contrasena.isNotEmpty;

  // El servidor limita a 5 intentos por minuto; si no indica la espera, se usa un minuto.
  static const _esperaPorOmision = Duration(seconds: 60);

  Timer? _temporizador;
  bool _bloqueado = false;

  /// RF-04.3: tras un 429 no se puede enviar hasta que pase el tiempo que dijo el servidor.
  void _bloquear(Duration espera) {
    _bloqueado = true;
    _temporizador?.cancel();
    _temporizador = Timer(espera, () {
      _bloqueado = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  void cambiarCorreo(String valor) {
    _correo = valor.trim();
    _errorCorreo = null;
    _borrarAviso();
    notifyListeners();
  }

  void cambiarContrasena(String valor) {
    _contrasena = valor;
    _borrarAviso();
    notifyListeners();
  }

  // Mientras dura el bloqueo, el aviso explica por qué el botón está apagado.
  void _borrarAviso() {
    if (!_bloqueado) _mensajeError = null;
  }

  Future<void> enviar() async {
    _cargando = true;
    _mensajeError = null;
    notifyListeners();
    try {
      _sesion = await _repositorio.iniciarSesion(correo: _correo, contrasena: _contrasena);
    } on CredencialesIncorrectas {
      _mensajeError = TextosApp.credencialesIncorrectas;
    } on CuentaNoActiva catch (e) {
      _mensajeError = e.mensaje;
    } on DemasiadosIntentos catch (e) {
      _mensajeError = TextosApp.demasiadosIntentos;
      _bloquear(e.espera ?? _esperaPorOmision);
    } on Object {
      // Sin red, tiempo agotado o respuesta inesperada del servidor.
      _mensajeError = TextosApp.errorConexion;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
