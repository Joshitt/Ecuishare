import 'package:flutter/foundation.dart';

import '../datos/repositorios/repositorio_avisos.dart';

/// Cuántos avisos hay sin leer: enciende el punto de la campana (RF-82).
/// Vive en `compartido` porque la barra superior es de todas las pantallas principales.
class ContadorAvisosVm extends ChangeNotifier {
  ContadorAvisosVm(this._repositorio);

  final RepositorioAvisos _repositorio;

  int _sinLeer = 0;
  int get sinLeer => _sinLeer;

  Future<void> cargar() async {
    try {
      _sinLeer = (await _repositorio.avisos()).sinLeer;
      notifyListeners();
    } on Object {
      // La campana es un extra: si falla, se queda como estaba y la pantalla sigue.
    }
  }
}
