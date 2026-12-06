import 'package:flutter/foundation.dart';

import '../../datos/modelos/estado_conexion.dart';
import '../../datos/repositorios/repositorio_conexion.dart';

/// Estado de la prueba de conexión con el servidor (pantalla de desarrollo).
class DiagnosticoVm extends ChangeNotifier {
  DiagnosticoVm(this._repositorio);

  final RepositorioConexion _repositorio;

  bool _probando = false;
  EstadoConexion? _resultado;

  bool get probando => _probando;

  /// `null` hasta que se pruebe por primera vez.
  EstadoConexion? get resultado => _resultado;

  Future<void> probarConexion() async {
    _probando = true;
    notifyListeners();
    _resultado = await _repositorio.comprobar();
    _probando = false;
    notifyListeners();
  }
}
