import 'package:flutter/foundation.dart';

import '../../datos/clave_idempotencia.dart';
import '../../datos/modelos/detalle_evento.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/modelos/solicitud_rechazada.dart';
import '../../datos/repositorios/repositorio_eventos.dart';
import 'cancelacion_vm.dart';

enum EstadoDetalle { cargando, listo, error, noDisponible, sesionVencida }

enum EstadoContinuar { sinEnviar, enviando, enviado, rechazado, error, noDisponible }

/// Estado del detalle de un evento (RF-43.3).
class DetalleEventoVm extends ChangeNotifier {
  DetalleEventoVm(this._repositorio, this._id, {this._cancelaciones, this._decisiones, this._reloj = DateTime.now});

  final RepositorioDetalleEvento _repositorio;
  final int _id;
  final RepositorioCancelaciones? _cancelaciones;
  final RepositorioDecisiones? _decisiones;
  final DateTime Function() _reloj;

  EstadoDetalle _estado = EstadoDetalle.cargando;
  DetalleEvento? _detalle;
  EstadoContinuar _estadoContinuar = EstadoContinuar.sinEnviar;
  String? _avisoContinuar;
  String? _clave;
  String? _cambiosEnviados;

  EstadoDetalle get estado => _estado;

  /// Tiene valor cuando [estado] es [EstadoDetalle.listo].
  DetalleEvento? get detalle => _detalle;

  /// Si se ofrece cancelar el evento o sus artículos (RF-84).
  bool get puedeCancelar =>
      _cancelaciones != null && _estado == EstadoDetalle.listo && _detalle!.admiteCancelacion(_reloj());

  /// Una cancelación nueva, de [articulo] o de todo el evento. Solo con [puedeCancelar].
  CancelacionVm cancelacion([ArticuloEvento? articulo]) =>
      CancelacionVm(_cancelaciones!, _detalle!, articulo: articulo, reloj: _reloj);

  EstadoContinuar get estadoContinuar => _estadoContinuar;

  /// Explicación del servidor cuando [estadoContinuar] es [EstadoContinuar.rechazado].
  String? get avisoContinuar => _avisoContinuar;

  /// RF-47: hay cambios sin responder y quedan artículos con los que seguir.
  bool get puedeContinuar =>
      _decisiones != null &&
      _estado == EstadoDetalle.listo &&
      _detalle!.porDecidir.isNotEmpty &&
      _detalle!.unidadesVigentes > 0;

  Future<void> continuar() async {
    if (!puedeContinuar || _estadoContinuar == EstadoContinuar.enviando) return;
    final cambios = [for (final cambio in _detalle!.porDecidir) cambio.id];
    // Reintentar lo mismo lleva la misma clave.
    if (cambios.join(',') != _cambiosEnviados) {
      _cambiosEnviados = cambios.join(',');
      _clave = nuevaClaveIdempotencia();
    }
    _estadoContinuar = EstadoContinuar.enviando;
    notifyListeners();
    try {
      await _decisiones!.continuar(_id, cambios: cambios, clave: _clave!);
      _estadoContinuar = EstadoContinuar.enviado;
    } on SolicitudRechazada catch (rechazo) {
      _avisoContinuar = rechazo.mensaje;
      _estadoContinuar = EstadoContinuar.rechazado;
    } on SesionVencida {
      _estado = EstadoDetalle.sesionVencida;
    } on FuncionNoDisponible {
      _estadoContinuar = EstadoContinuar.noDisponible;
    } on Object {
      _estadoContinuar = EstadoContinuar.error;
    }
    notifyListeners();
    // Con respuesta del servidor, el evento pudo haber cambiado.
    if (_estadoContinuar == EstadoContinuar.enviado || _estadoContinuar == EstadoContinuar.rechazado) await cargar();
  }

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
