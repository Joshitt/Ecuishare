import 'package:flutter/foundation.dart';

import '../../datos/modelos/sesion.dart';
import '../../datos/repositorios/repositorio_autenticacion.dart';

/// A dónde ir al abrir la app (RF-09).
enum EstadoArranque { cargando, conSesion, sinSesion, error }

/// Intenta recuperar la sesión guardada al abrir la app.
class ArranqueVm extends ChangeNotifier {
  ArranqueVm(this._repositorio);

  final RepositorioAutenticacion _repositorio;

  EstadoArranque _estado = EstadoArranque.cargando;
  Sesion? _sesion;

  EstadoArranque get estado => _estado;
  Sesion? get sesion => _sesion;

  /// También sirve para "Reintentar".
  Future<void> recuperar() async {
    _estado = EstadoArranque.cargando;
    notifyListeners();
    try {
      _sesion = await _repositorio.recuperarSesion();
      _estado = _sesion == null ? EstadoArranque.sinSesion : EstadoArranque.conSesion;
    } on Object {
      // Sin red o servidor caído: la sesión guardada se conserva.
      _estado = EstadoArranque.error;
    }
    notifyListeners();
  }
}
