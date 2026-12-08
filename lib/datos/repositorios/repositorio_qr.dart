import 'dart:convert';

import '../../nucleo/almacen_pendiente.dart';
import '../modelos/entrega_qr.dart';
import '../modelos/qr_pendiente.dart';
import '../servicios/servicio_qr.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioQr {
  /// Qué se entrega con [codigo] (RF-13). No registra nada.
  Future<EntregaQr> validar(String codigo);

  /// Registra la recepción (RF-14, RF-15). Con la misma [clave] no se registra dos veces.
  Future<void> aceptar(String codigo, {required String confirmacion, required String clave});

  /// La operación que espera conexión, si hay una (RNF-14).
  Future<QrPendiente?> pendiente();

  /// Reemplaza a la anterior: solo se guarda una.
  Future<void> guardarPendiente(QrPendiente pendiente);

  Future<void> borrarPendiente();
}

class RepositorioQrApi implements RepositorioQr {
  RepositorioQrApi(this._servicio, this._sesion, this._almacen);

  final ServicioQr _servicio;
  final RepositorioSesion _sesion;
  final AlmacenPendiente _almacen;

  @override
  Future<EntregaQr> validar(String codigo) async {
    final json = await _sesion.conAcceso((token) => _servicio.validar(token, codigo));
    return EntregaQr.fromJson(json['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> aceptar(String codigo, {required String confirmacion, required String clave}) =>
      _sesion.conAcceso((token) => _servicio.aceptar(token, codigo, confirmacion: confirmacion, clave: clave));

  @override
  Future<QrPendiente?> pendiente() async {
    try {
      final guardado = await _almacen.leerPendiente();
      return guardado == null ? null : QrPendiente.fromJson(jsonDecode(guardado) as Map<String, dynamic>);
    } on Object {
      // Ilegible (p. ej. al restaurar el teléfono): se vuelve a escanear.
      return null;
    }
  }

  @override
  Future<void> guardarPendiente(QrPendiente pendiente) => _almacen.guardarPendiente(jsonEncode(pendiente.toJson()));

  @override
  Future<void> borrarPendiente() => _almacen.borrarPendiente();
}
