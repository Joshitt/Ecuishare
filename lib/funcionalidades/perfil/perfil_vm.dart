import 'package:flutter/foundation.dart';

import '../../datos/repositorios/repositorio_autenticacion.dart';

/// Estado de Perfil. Por ahora solo el cierre de sesión (RF-08).
class PerfilVm extends ChangeNotifier {
  PerfilVm(this._repositorio);

  final RepositorioAutenticacion _repositorio;

  bool _cargando = false;
  bool get cargando => _cargando;

  /// Queda en carga al terminar: la pantalla se abandona enseguida.
  Future<void> cerrarSesion() async {
    _cargando = true;
    notifyListeners();
    await _repositorio.cerrarSesion();
  }
}
