import 'package:flutter/foundation.dart';

import '../../datos/modelos/detalle_evento.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_eventos.dart';

enum EstadoDetalle { cargando, listo, error, noDisponible, sesionVencida }

/// Estado del detalle de un evento (RF-43.3).
class DetalleEventoVm extends ChangeNotifier {
  DetalleEventoVm(this._repositorio, this._id);

  final RepositorioDetalleEvento _repositorio;
  final int _id;

  EstadoDetalle _estado = EstadoDetalle.cargando;
  DetalleEvento? _detalle;

  EstadoDetalle get estado => _estado;

  /// Tiene valor cuando [estado] es [EstadoDetalle.listo].
  DetalleEvento? get detalle => _detalle;

  /// También sirve para "Reintentar".
  Future<void> cargar() async {
    _estado = EstadoDetalle.cargando;
    notifyListeners();
    try {
      _detalle = await _repositorio.detalle(_id);
      _estado = EstadoDetalle.listo;
    } on SesionVencida {
      _estado = EstadoDetalle.sesionVencida;
    } on FuncionNoDisponible {
      _estado = EstadoDetalle.noDisponible;
    } on Object {
      _estado = EstadoDetalle.error;
    }
    notifyListeners();
  }
}
