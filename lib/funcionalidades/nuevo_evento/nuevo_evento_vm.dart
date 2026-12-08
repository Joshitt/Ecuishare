import 'package:flutter/foundation.dart';

import '../../datos/modelos/espacio.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/intervalo_rechazado.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_catalogo.dart';
import '../../datos/repositorios/repositorio_fotos.dart';

enum EstadoEspacios { cargando, listo, error, noDisponible, intervaloRechazado, sesionVencida }

/// Datos del evento que se está creando (RF-37).
class NuevoEventoVm extends ChangeNotifier {
  NuevoEventoVm(this._catalogo, {this._reloj = DateTime.now, this._fotos});

  final RepositorioCatalogo _catalogo;
  final DateTime Function() _reloj;
  final RepositorioFotos? _fotos;

  /// La foto de un artículo del catálogo (SC-006).
  Future<Uint8List?> foto(String url) async => _fotos?.foto(url);

  String _nombre = '';
  String _objetivo = '';
  String _justificacion = '';
  DateTime? _inicio;
  DateTime? _fin;
  DateTime? _recogida;
  DateTime? _devolucion;
  Espacio? _espacio;
  EstadoEspacios _estadoEspacios = EstadoEspacios.cargando;
  List<Espacio> _espacios = const [];

  /// Número de la consulta vigente: las respuestas anteriores se descartan.
  int _consulta = 0;

  String get nombre => _nombre;
  String get objetivo => _objetivo;
  String get justificacion => _justificacion;
  DateTime? get inicio => _inicio;
  DateTime? get fin => _fin;
  DateTime? get recogida => _recogida;
  DateTime? get devolucion => _devolucion;
  Espacio? get espacio => _espacio;
  EstadoEspacios get estadoEspacios => _estadoEspacios;
  List<Espacio> get espacios => _espacios;

  // RF-37.2 a RF-37.4. Cada error se señala en la fecha que falla.
  bool get inicioNoFuturo => _inicio != null && !_inicio!.isAfter(_reloj());
  bool get finNoPosterior => _inicio != null && _fin != null && !_fin!.isAfter(_inicio!);
  bool get recogidaTardia => _inicio != null && _recogida != null && _recogida!.isAfter(_inicio!);
  bool get devolucionTemprana => _fin != null && _devolucion != null && _devolucion!.isBefore(_fin!);

  /// El catálogo necesita un intervalo que avance.
  bool get puedeElegirEspacio => _recogida != null && _devolucion != null && _devolucion!.isAfter(_recogida!);

  bool get puedeContinuar =>
      [_nombre, _objetivo, _justificacion].every((texto) => texto.trim().isNotEmpty) &&
      [_inicio, _fin, _recogida, _devolucion].every((fecha) => fecha != null) &&
      !(inicioNoFuturo || finNoPosterior || recogidaTardia || devolucionTemprana) &&
      _espacio != null;

  void cambiarNombre(String valor) => _cambiar(() => _nombre = valor);
  void cambiarObjetivo(String valor) => _cambiar(() => _objetivo = valor);
  void cambiarJustificacion(String valor) => _cambiar(() => _justificacion = valor);
  void cambiarInicio(DateTime valor) => _cambiar(() => _inicio = valor);
  void cambiarFin(DateTime valor) => _cambiar(() => _fin = valor);
  void elegirEspacio(Espacio valor) => _cambiar(() => _espacio = valor);

  void cambiarRecogida(DateTime valor) {
    if (valor == _recogida) return;
    _cambiar(() {
      _recogida = valor;
      _descartarEspacio();
    });
  }

  void cambiarDevolucion(DateTime valor) {
    if (valor == _devolucion) return;
    _cambiar(() {
      _devolucion = valor;
      _descartarEspacio();
    });
  }

  /// La disponibilidad es de un intervalo: con otro, hay que volver a comprobarla.
  void _descartarEspacio() {
    _espacio = null;
    _espacios = const [];
    _consulta++;
  }

  void _cambiar(VoidCallback cambio) {
    cambio();
    notifyListeners();
  }

  /// El inicio pudo dejar de ser futuro mientras la pantalla estaba abierta.
  bool comprobar() {
    notifyListeners();
    return puedeContinuar;
  }

  /// También sirve para "Reintentar".
  Future<void> cargarEspacios() async {
    if (!puedeElegirEspacio) return;
    final consulta = ++_consulta;
    _estadoEspacios = EstadoEspacios.cargando;
    notifyListeners();
    var espacios = const <Espacio>[];
    var estado = EstadoEspacios.listo;
    try {
      espacios = await _catalogo.espaciosDisponibles(_recogida!, _devolucion!);
    } on SesionVencida {
      estado = EstadoEspacios.sesionVencida;
    } on FuncionNoDisponible {
      estado = EstadoEspacios.noDisponible;
    } on IntervaloRechazado {
      estado = EstadoEspacios.intervaloRechazado;
    } on Object {
      estado = EstadoEspacios.error;
    }
    if (consulta != _consulta) return;
    _espacios = List.unmodifiable(espacios);
    _estadoEspacios = estado;
    notifyListeners();
  }
}
