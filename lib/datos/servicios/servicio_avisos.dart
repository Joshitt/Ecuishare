import 'dart:convert';

import '../../nucleo/red/cliente_api.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/token_vencido.dart';

/// Endpoints de avisos (el servidor los llama "notificaciones").
class ServicioAvisos {
  ServicioAvisos(this._api);

  final ClienteApi _api;

  /// `GET /notificaciones`: mis avisos, del más reciente al más antiguo, y `sin_leer`.
  Future<Map<String, dynamic>> notificaciones(String tokenAcceso, {int pagina = 1}) async {
    final ruta = pagina == 1 ? '/notificaciones' : '/notificaciones?page=$pagina';
    final respuesta = await _api.get(ruta, token: tokenAcceso);
    _comprobar(respuesta.statusCode, 200, 'GET $ruta');
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  /// `PATCH /notificaciones/{id}/leer`.
  Future<void> leer(String tokenAcceso, int id) => _marcar('/notificaciones/$id/leer', tokenAcceso);

  /// `PATCH /notificaciones/leer-todas`.
  Future<void> leerTodas(String tokenAcceso) => _marcar('/notificaciones/leer-todas', tokenAcceso);

  Future<void> _marcar(String ruta, String tokenAcceso) async {
    final respuesta = await _api.patch(ruta, token: tokenAcceso);
    _comprobar(respuesta.statusCode, 204, 'PATCH $ruta');
  }

  void _comprobar(int codigo, int esperado, String peticion) {
    if (codigo == 401) throw const TokenVencido();
    if (const [404, 405, 501, 503].contains(codigo)) throw const FuncionNoDisponible();
    if (codigo != esperado) throw Exception('$peticion respondió $codigo');
  }
}
