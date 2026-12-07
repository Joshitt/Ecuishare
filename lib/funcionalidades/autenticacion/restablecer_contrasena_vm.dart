import 'package:flutter/foundation.dart';

import '../../datos/modelos/demasiados_intentos.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/repositorios/repositorio_recuperacion.dart';
import '../../nucleo/textos.dart';
import 'crear_cuenta_vm.dart';

/// Estado de la pantalla "Restablecer contraseña" (RF-05).
class RestablecerContrasenaVm extends ChangeNotifier {
  RestablecerContrasenaVm(this._repositorio);

  final RepositorioRecuperacion _repositorio;

  String _correo = '';
  bool _enviado = false;
  bool _cargando = false;

  bool get cargando => _cargando;

  String? _aviso;

  /// Por qué no se pudo pedir el enlace; `null` si no hay fallo.
  String? get aviso => _aviso;

  /// `true` cuando el servidor aceptó el pedido; la vista muestra el aviso.
  bool get enviado => _enviado;

  bool get puedeEnviar => !_cargando && CrearCuentaVm.formatoCorreo.hasMatch(_correo);

  void cambiarCorreo(String valor) {
    _correo = valor.trim();
    notifyListeners();
  }

  Future<void> enviar() async {
    _cargando = true;
    _aviso = null;
    notifyListeners();
    try {
      await _repositorio.pedirEnlace(_correo);
      _enviado = true;
    } on DemasiadosIntentos {
      _aviso = TextosApp.demasiadosIntentos;
    } on FuncionNoDisponible {
      _aviso = TextosApp.funcionNoDisponible;
    } on Object {
      _aviso = TextosApp.errorConexion;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
