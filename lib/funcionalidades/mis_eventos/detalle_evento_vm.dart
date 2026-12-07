import 'package:flutter/foundation.dart';

import '../../datos/modelos/detalle_evento.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_eventos.dart';
import 'cancelacion_vm.dart';

enum EstadoDetalle { cargando, listo, error, noDisponible, sesionVencida }

/// Estado del detalle de un evento (RF-43.3).
class DetalleEventoVm extends ChangeNotifier {
  DetalleEventoVm(this._repositorio, this._id, {this._cancelaciones, this._reloj = DateTime.now});

  final RepositorioDetalleEvento _repositorio;
  final int _id;
  final RepositorioCancelaciones? _cancelaciones;
  final DateTime Function() _reloj;

  EstadoDetalle _estado = EstadoDetalle.cargando;
  DetalleEvento? _detalle;

  EstadoDetalle get estado => _estado;

  /// Tiene valor cuando [estado] es [EstadoDetalle.listo].
  DetalleEvento? get detalle => _detalle;

  /// Si se ofrece cancelar el evento o sus artículos (RF-84).
  bool get puedeCancelar =>
      _cancelaciones != null && _estado == EstadoDetalle.listo && _detalle!.admiteCancelacion(_reloj());

  /// Una cancelación nueva, de [articulo] o de todo el evento. Solo con [puedeCancelar].
  CancelacionVm cancelacion([ArticuloEvento? articulo]) =>
      CancelacionVm(_cancelaciones!, _detalle!, articulo: articulo, reloj: _reloj);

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
