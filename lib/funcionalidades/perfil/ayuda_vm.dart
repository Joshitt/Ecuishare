import 'package:flutter/foundation.dart';

import '../../datos/modelos/ayuda.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/repositorios/repositorio_perfil.dart';
import 'estado_carga.dart';

/// Estado de "Ayuda y soporte".
class AyudaVm extends ChangeNotifier {
  AyudaVm(this._repositorio);

  final RepositorioAyuda _repositorio;

  EstadoCarga _estado = EstadoCarga.cargando;
  Ayuda? _ayuda;

  EstadoCarga get estado => _estado;
  Ayuda? get ayuda => _ayuda;

  /// También sirve para "Reintentar".
  Future<void> cargar() async {
    _estado = EstadoCarga.cargando;
    notifyListeners();
    try {
      _ayuda = await _repositorio.ayuda();
      _estado = EstadoCarga.listo;
    } on SesionVencida {
      _estado = EstadoCarga.sesionVencida;
    } on FuncionNoDisponible {
      _estado = EstadoCarga.noDisponible;
    } on Object {
      _estado = EstadoCarga.error;
    }
    notifyListeners();
  }
}
