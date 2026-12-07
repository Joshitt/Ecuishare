import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/intervalo_rechazado.dart';
import '../../datos/modelos/nueva_solicitud.dart';
import '../../datos/modelos/recurso.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/modelos/solicitud_rechazada.dart';
import '../../datos/repositorios/repositorio_catalogo.dart';
import '../../datos/repositorios/repositorio_eventos.dart';
import 'nuevo_evento_vm.dart';

enum EstadoCatalogo { cargando, listo, error, noDisponible, intervaloRechazado, sesionVencida }

enum EstadoEnvio { listo, enviando, enviado, rechazado, error, noDisponible, sesionVencida }

/// Lo que se pide para el evento y su envío a aprobación (RF-38, RF-59, RF-68).
/// Vive mientras el formulario: así lo elegido no se pierde al ir y volver.
class SolicitudVm extends ChangeNotifier {
  SolicitudVm(this.evento, this._recursosDisponibles, this._registro);

  /// Los datos capturados en el formulario.
  final NuevoEventoVm evento;
  final RepositorioRecursos _recursosDisponibles;
  final RepositorioNuevaSolicitud _registro;

  EstadoCatalogo _estadoCatalogo = EstadoCatalogo.cargando;
  EstadoEnvio _estadoEnvio = EstadoEnvio.listo;
  List<Recurso> _recursos = const [];
  final _elegidos = <String, Eleccion>{};
  bool _seleccionAjustada = false;
  String? _avisoRechazo;
  String? _clave;
  String? _contenidoEnviado;

  /// Número de la consulta vigente: las respuestas anteriores se descartan.
  int _consulta = 0;

  EstadoCatalogo get estadoCatalogo => _estadoCatalogo;
  EstadoEnvio get estadoEnvio => _estadoEnvio;
  List<Recurso> get recursos => _recursos;
  List<Eleccion> get elegidos => List.unmodifiable(_elegidos.values);

  /// Se quitó o redujo algo porque ya no está disponible.
  bool get seleccionAjustada => _seleccionAjustada;

  /// La explicación del servidor cuando [estadoEnvio] es [EstadoEnvio.rechazado].
  String? get avisoRechazo => _avisoRechazo;

  int cantidadDe(Recurso recurso) => _elegidos[recurso.clave]?.cantidad ?? 0;

  /// Nunca pasa de las unidades libres; en cero deja de estar elegido.
  void cambiarCantidad(Recurso recurso, int cantidad) {
    final nueva = cantidad.clamp(0, recurso.libres);
    if (nueva == 0) {
      _elegidos.remove(recurso.clave);
    } else {
      _elegidos[recurso.clave] = Eleccion(recurso, nueva);
    }
    _seleccionAjustada = false;
    _estadoEnvio = EstadoEnvio.listo;
    notifyListeners();
  }

  /// La disponibilidad es del intervalo actual. También sirve para "Reintentar".
  Future<void> cargar() async {
    final consulta = ++_consulta;
    _estadoCatalogo = EstadoCatalogo.cargando;
    _estadoEnvio = EstadoEnvio.listo;
    notifyListeners();
    var recursos = const <Recurso>[];
    var estado = EstadoCatalogo.listo;
    try {
      recursos = await _recursosDisponibles.recursosDisponibles(evento.recogida!, evento.devolucion!);
    } on SesionVencida {
      estado = EstadoCatalogo.sesionVencida;
    } on FuncionNoDisponible {
      estado = EstadoCatalogo.noDisponible;
    } on IntervaloRechazado {
      estado = EstadoCatalogo.intervaloRechazado;
    } on Object {
      estado = EstadoCatalogo.error;
    }
    if (consulta != _consulta) return;
    _recursos = List.unmodifiable(recursos);
    _estadoCatalogo = estado;
    if (estado == EstadoCatalogo.listo) _ajustarSeleccion();
    notifyListeners();
  }

  void _ajustarSeleccion() {
    final vigentes = {for (final recurso in _recursos) recurso.clave: recurso};
    _seleccionAjustada = false;
    for (final MapEntry(key: clave, value: eleccion) in _elegidos.entries.toList()) {
      final recurso = vigentes[clave];
      final cantidad = min(eleccion.cantidad, recurso?.libres ?? 0);
      if (cantidad < eleccion.cantidad) _seleccionAjustada = true;
      if (recurso == null || cantidad == 0) {
        _elegidos.remove(clave);
      } else {
        _elegidos[clave] = Eleccion(recurso, cantidad);
      }
    }
  }

  Future<void> confirmar() async {
    if (_estadoEnvio == EstadoEnvio.enviando) return;
    final solicitud = _solicitud();
    _prepararClave(solicitud);
    _estadoEnvio = EstadoEnvio.enviando;
    notifyListeners();
    try {
      await _registro.registrar(solicitud, clave: _clave!);
      _estadoEnvio = EstadoEnvio.enviado;
    } on SolicitudRechazada catch (rechazo) {
      _avisoRechazo = rechazo.mensaje;
      // El servidor recuerda el rechazo con esa clave: el siguiente intento lleva otra.
      _contenidoEnviado = null;
      _estadoEnvio = EstadoEnvio.rechazado;
    } on SesionVencida {
      _estadoEnvio = EstadoEnvio.sesionVencida;
    } on FuncionNoDisponible {
      _estadoEnvio = EstadoEnvio.noDisponible;
    } on Object {
      _estadoEnvio = EstadoEnvio.error;
    }
    notifyListeners();
  }

  NuevaSolicitud _solicitud() => NuevaSolicitud(
        nombre: evento.nombre.trim(),
        objetivo: evento.objetivo.trim(),
        justificacion: evento.justificacion.trim(),
        inicio: evento.inicio!,
        fin: evento.fin!,
        recogida: evento.recogida!,
        devolucion: evento.devolucion!,
        espacio: evento.espacio!,
        elegidos: elegidos,
      );

  /// Reintentar lo mismo repite la clave, para no crear una segunda solicitud.
  void _prepararClave(NuevaSolicitud solicitud) {
    final contenido = jsonEncode(solicitud.toJson());
    if (contenido == _contenidoEnviado) return;
    _contenidoEnviado = contenido;
    final azar = Random.secure();
    _clave = 'app-${List.generate(16, (_) => azar.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
  }
}
