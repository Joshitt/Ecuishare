import 'package:flutter/foundation.dart';

import '../../datos/modelos/aviso.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_avisos.dart';

enum EstadoAvisos { cargando, listo, error, noDisponible, sesionVencida }

/// Estado de la bandeja de notificaciones (RF-82).
class AvisosVm extends ChangeNotifier {
  AvisosVm(this._repositorio, {this._reloj = DateTime.now});

  final RepositorioAvisos _repositorio;
  final DateTime Function() _reloj;

  EstadoAvisos _estado = EstadoAvisos.cargando;
  List<Aviso> _avisos = const [];
  int _sinLeer = 0;
  int _pagina = 1;
  bool _hayMas = false;
  bool _cargandoMas = false;

  EstadoAvisos get estado => _estado;
  List<Aviso> get avisos => _avisos;
  int get sinLeer => _sinLeer;
  DateTime get ahora => _reloj();

  /// También sirve para "Reintentar".
  Future<void> cargar() async {
    _estado = EstadoAvisos.cargando;
    notifyListeners();
    try {
      final bandeja = await _repositorio.avisos();
      _pagina = 1;
      _hayMas = bandeja.avisos.isNotEmpty;
      _avisos = List.unmodifiable(_recientes(bandeja.avisos));
      _sinLeer = bandeja.sinLeer;
      _estado = EstadoAvisos.listo;
    } on SesionVencida {
      _estado = EstadoAvisos.sesionVencida;
    } on FuncionNoDisponible {
      _estado = EstadoAvisos.noDisponible;
    } on Object {
      _estado = EstadoAvisos.error;
    }
    notifyListeners();
  }

  /// Al acercarse al final de la lista. Si falla, se reintenta con el siguiente desplazamiento.
  Future<void> cargarMas() async {
    if (_estado != EstadoAvisos.listo || !_hayMas || _cargandoMas) return;
    _cargandoMas = true;
    try {
      final nuevos = await _repositorio.anteriores(_pagina + 1);
      _pagina++;
      if (nuevos.isEmpty) _hayMas = false;
      final vistos = {for (final a in _avisos) a.id};
      _avisos = List.unmodifiable([..._avisos, ..._recientes(nuevos).where((a) => !vistos.contains(a.id))]);
      notifyListeners();
    } on Object {
      // La lista que ya se ve se queda como está.
    } finally {
      _cargandoMas = false;
    }
  }

  /// La bandeja guarda 12 meses; al encontrar uno más viejo ya no hay que seguir.
  Iterable<Aviso> _recientes(List<Aviso> avisos) {
    final ahora = _reloj();
    final limite = DateTime(ahora.year - 1, ahora.month, ahora.day);
    final recientes = avisos.where((a) => !a.fecha.isBefore(limite)).toList();
    if (recientes.length < avisos.length) _hayMas = false;
    return recientes;
  }

  /// Se ve leído al instante; si el servidor falla, la próxima carga lo corrige.
  Future<void> leer(Aviso aviso) async {
    if (aviso.leido) return;
    _avisos = List.unmodifiable([for (final a in _avisos) a.id == aviso.id ? a.comoLeido() : a]);
    if (_sinLeer > 0) _sinLeer--;
    notifyListeners();
    try {
      await _repositorio.marcarLeido(aviso.id);
    } on Object {
      // Sin aviso en pantalla: no impide abrir el evento.
    }
  }

  Future<void> leerTodos() async {
    _avisos = List.unmodifiable([for (final a in _avisos) a.comoLeido()]);
    _sinLeer = 0;
    notifyListeners();
    try {
      await _repositorio.marcarTodos();
    } on Object {
      // La próxima carga muestra lo que el servidor tenga.
    }
  }
}
