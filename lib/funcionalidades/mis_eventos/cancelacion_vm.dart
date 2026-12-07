import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../datos/modelos/detalle_evento.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/modelos/solicitud_rechazada.dart';
import '../../datos/repositorios/repositorio_eventos.dart';

enum EstadoCancelacion { lista, enviando, enviada, rechazada, error, noDisponible, sesionVencida }

/// Una cancelación por confirmar: de todo el evento o de unas unidades de [articulo] (RF-84).
class CancelacionVm extends ChangeNotifier {
  CancelacionVm(this._repositorio, this._detalle, {this.articulo, this._reloj = DateTime.now});

  final RepositorioCancelaciones _repositorio;
  final DetalleEvento _detalle;
  final ArticuloEvento? articulo;
  final DateTime Function() _reloj;

  EstadoCancelacion _estado = EstadoCancelacion.lista;
  String _motivo = '';
  int _cantidad = 1;
  String? _aviso;
  String? _clave;
  Object? _contenidoEnviado;

  EstadoCancelacion get estado => _estado;
  int get cantidad => _cantidad;

  /// Explicación del servidor cuando [estado] es [EstadoCancelacion.rechazada].
  String? get aviso => _aviso;

  /// Se mandó al menos una vez: lo que muestra el detalle puede haber cambiado.
  bool get intentada => _clave != null;

  /// Soltar todo lo que queda es cancelar el evento; el servidor no lo admite como parcial.
  bool get esTotal => articulo == null || _cantidad == _detalle.unidadesVigentes;

  bool get dejaFalta => _detalle.plazoCancelacion?.dejaFalta(_reloj()) ?? false;

  bool get puedeConfirmar => _motivo.trim().isNotEmpty && _estado != EstadoCancelacion.enviando;

  void escribirMotivo(String texto) {
    _motivo = texto;
    notifyListeners();
  }

  void elegirCantidad(int total) {
    _cantidad = total.clamp(1, articulo?.unidades ?? 1);
    notifyListeners();
  }

  Future<void> confirmar() async {
    if (!puedeConfirmar) return;
    final motivo = _motivo.trim();
    final unidades = esTotal ? null : (ocupacionId: articulo!.ocupacionId, cantidad: _cantidad);
    _renovarClave((motivo, unidades));
    _estado = EstadoCancelacion.enviando;
    _aviso = null;
    notifyListeners();
    try {
      await _repositorio.cancelar(_detalle.evento.id, motivo: motivo, unidades: unidades, clave: _clave!);
      _estado = EstadoCancelacion.enviada;
    } on SolicitudRechazada catch (rechazo) {
      _aviso = rechazo.mensaje;
      _estado = EstadoCancelacion.rechazada;
    } on SesionVencida {
      _estado = EstadoCancelacion.sesionVencida;
    } on FuncionNoDisponible {
      _estado = EstadoCancelacion.noDisponible;
    } on Object {
      _estado = EstadoCancelacion.error;
    }
    notifyListeners();
  }

  /// Reintentar lo mismo lleva la misma clave, para que el servidor no cancele dos veces.
  void _renovarClave(Object contenido) {
    if (contenido == _contenidoEnviado) return;
    _contenidoEnviado = contenido;
    final azar = Random.secure();
    _clave = 'app-${List.generate(16, (_) => azar.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
  }
}
