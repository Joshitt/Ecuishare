import 'package:flutter/foundation.dart';

import '../../datos/modelos/evento.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_eventos.dart';

enum EstadoMisEventos { cargando, listo, error, noDisponible, sesionVencida }

/// Estado de Mis eventos (RF-43 modificado: solo "Próximos" y "Pasados").
class MisEventosVm extends ChangeNotifier {
  MisEventosVm(this._repositorio, {this._reloj = DateTime.now});

  final RepositorioEventos _repositorio;
  final DateTime Function() _reloj;

  static const _cerrados = {
    EstadoEvento.devuelto,
    EstadoEvento.cancelado,
    EstadoEvento.rechazado,
    EstadoEvento.expirado,
    EstadoEvento.noRecogido,
  };

  EstadoMisEventos _estado = EstadoMisEventos.cargando;
  List<Evento> _proximos = const [];
  List<Evento> _pasados = const [];

  EstadoMisEventos get estado => _estado;
  List<Evento> get proximos => _proximos;
  List<Evento> get pasados => _pasados;

  /// También sirve para "Reintentar" y para actualizar una lista ya visible: en ese caso
  /// no se borra mientras llega la respuesta ni si falla la red.
  Future<void> cargar() async {
    final actualizando = _estado == EstadoMisEventos.listo;
    if (!actualizando) {
      _estado = EstadoMisEventos.cargando;
      notifyListeners();
    }
    try {
      _separar(await _repositorio.misEventos());
      _estado = EstadoMisEventos.listo;
    } on SesionVencida {
      _estado = EstadoMisEventos.sesionVencida;
    } on FuncionNoDisponible {
      if (!actualizando) _estado = EstadoMisEventos.noDisponible;
    } on Object {
      if (!actualizando) _estado = EstadoMisEventos.error;
    }
    notifyListeners();
  }

  void _separar(List<Evento> eventos) {
    final ahora = _reloj();
    bool paso(Evento e) => _cerrados.contains(e.estado) || e.devolucion.isBefore(ahora);

    _proximos = List.unmodifiable(eventos.where((e) => !paso(e)).toList()..sort((a, b) => a.inicio.compareTo(b.inicio)));
    _pasados = List.unmodifiable(eventos.where(paso).toList()..sort((a, b) => b.inicio.compareTo(a.inicio)));
  }
}
