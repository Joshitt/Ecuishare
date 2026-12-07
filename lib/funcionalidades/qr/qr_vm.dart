import 'package:flutter/foundation.dart';

import '../../datos/clave_idempotencia.dart';
import '../../datos/modelos/codigo_no_valido.dart';
import '../../datos/modelos/entrega_qr.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/qr_pendiente.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/modelos/solicitud_rechazada.dart';
import '../../datos/repositorios/repositorio_qr.dart';
import '../../nucleo/textos.dart';

enum EstadoQr { cargando, escaneando, validando, revisando, enviando, confirmada, pendiente, sesionVencida }

/// Estado de la pestaña QR: escanear, revisar la lista y confirmar la recepción
/// (RF-13, RF-14) o la devolución (RF-19), con un pendiente cuando no hay red (RNF-14).
class QrVm extends ChangeNotifier {
  QrVm(this._repositorio);

  final RepositorioQr _repositorio;

  /// Los QR de Ecuishare son 32 caracteres hexadecimales.
  static final _formato = RegExp(r'^[0-9a-f]{32}$');

  EstadoQr _estado = EstadoQr.cargando;
  EntregaQr? _entrega;
  QrPendiente? _pendiente;
  String? _codigo;
  String? _rechazado;
  String? _aviso;
  bool _sinServicio = false;
  bool _desechada = false;
  bool _leyendoPendiente = false;

  EstadoQr get estado => _estado;

  /// Tiene valor cuando [estado] es [EstadoQr.revisando].
  EntregaQr? get entrega => _entrega;

  /// Por qué no sirvió el último código; se muestra sobre el visor.
  String? get aviso => _aviso;

  /// Con [EstadoQr.pendiente]: lo que falta es enviar una confirmación ya hecha.
  bool get faltaConfirmar => _pendiente?.esAceptacion ?? false;

  /// Con [EstadoQr.confirmada]: lo registrado fue una devolución y no una recepción.
  bool get devolucionRegistrada => _pendiente?.esDevolucion ?? false;

  /// Con [EstadoQr.pendiente]: el servidor contestó que no ofrece la función.
  bool get sinServicio => _sinServicio;

  /// Al abrir la pestaña y al volver a la app: reintenta lo pendiente.
  Future<void> cargar() async {
    if (_ocupada || _leyendoPendiente) return;
    // Un rechazo por horario puede haberse resuelto: se permite releer el mismo código.
    _rechazado = null;
    _leyendoPendiente = true;
    final guardado = await _repositorio.pendiente();
    _leyendoPendiente = false;
    if (guardado != null) return _enviar(guardado);
    if (_estado == EstadoQr.cargando) _cambiar(EstadoQr.escaneando);
  }

  Future<void> reintentar() async {
    if (_estado == EstadoQr.pendiente) await _enviar(_pendiente!);
  }

  /// La cámara entrega el mismo código muchas veces seguidas: solo se atiende al escanear.
  Future<void> leer(String codigo) async {
    if (_estado != EstadoQr.escaneando || codigo == _rechazado) return;
    if (!_formato.hasMatch(codigo)) return _rechazar(codigo, TextosApp.codigoNoValido);
    await _enviar(QrPendiente(codigo: codigo));
  }

  /// RF-13.4, RF-19: el solicitante confirma la lista que está viendo.
  Future<void> confirmar() async {
    if (_estado != EstadoQr.revisando) return;
    final aceptacion = QrPendiente(
      codigo: _codigo!,
      confirmacion: _entrega!.confirmacion,
      clave: nuevaClaveIdempotencia(),
      esDevolucion: _entrega!.esDevolucion,
    );
    _cambiar(EstadoQr.enviando);
    // Se guarda antes de enviar: si la app se cierra a medias, se repite con la misma clave.
    await _guardar(aceptacion);
    await _enviar(aceptacion);
  }

  /// Deja la lista, el comprobante o el pendiente y vuelve a la cámara.
  Future<void> escanearOtro() async {
    if (_ocupada) return;
    _aviso = null;
    _rechazado = null;
    _cambiar(EstadoQr.escaneando);
    await _repositorio.borrarPendiente();
  }

  bool get _ocupada => _estado == EstadoQr.validando || _estado == EstadoQr.enviando;

  Future<void> _enviar(QrPendiente operacion) async {
    _pendiente = operacion;
    _codigo = operacion.codigo;
    _aviso = null;
    _sinServicio = false;
    _cambiar(operacion.esAceptacion ? EstadoQr.enviando : EstadoQr.validando);
    try {
      operacion.esAceptacion ? await _aceptar(operacion) : await _validar(operacion.codigo);
    } on CodigoNoValido {
      await _descartar(operacion.codigo, TextosApp.codigoNoValido);
    } on SolicitudRechazada catch (rechazo) {
      await _descartar(operacion.codigo, rechazo.mensaje);
    } on SesionVencida {
      _cambiar(EstadoQr.sesionVencida);
    } on FuncionNoDisponible {
      _sinServicio = true;
      await _dejarPendiente(operacion);
    } on Object {
      await _dejarPendiente(operacion);
    }
  }

  Future<void> _validar(String codigo) async {
    final entrega = await _repositorio.validar(codigo);
    await _repositorio.borrarPendiente();
    _entrega = entrega;
    _cambiar(EstadoQr.revisando);
  }

  Future<void> _aceptar(QrPendiente operacion) async {
    await _repositorio.aceptar(operacion.codigo, confirmacion: operacion.confirmacion!, clave: operacion.clave!);
    await _repositorio.borrarPendiente();
    _cambiar(EstadoQr.confirmada);
  }

  Future<void> _dejarPendiente(QrPendiente operacion) async {
    // Con la pantalla cerrada pudo haberse cerrado la sesión: no se vuelve a escribir.
    if (_desechada) return;
    await _guardar(operacion);
    _cambiar(EstadoQr.pendiente);
  }

  /// Si el almacén falla, la operación sigue en memoria y se puede reintentar.
  Future<void> _guardar(QrPendiente operacion) async {
    try {
      await _repositorio.guardarPendiente(operacion);
    } on Object {
      // Sin nada que registrar: el error podría llevar el código.
    }
  }

  /// El servidor ya respondió que no: reintentar daría lo mismo.
  Future<void> _descartar(String codigo, String aviso) async {
    await _repositorio.borrarPendiente();
    _rechazar(codigo, aviso);
  }

  void _rechazar(String codigo, String aviso) {
    _rechazado = codigo;
    _aviso = aviso;
    _cambiar(EstadoQr.escaneando);
  }

  void _cambiar(EstadoQr estado) {
    _estado = estado;
    if (!_desechada) notifyListeners();
  }

  @override
  void dispose() {
    _desechada = true;
    super.dispose();
  }
}
