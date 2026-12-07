import 'dart:convert';

import '../../nucleo/red/cliente_api.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/token_vencido.dart';

/// Endpoints de eventos (el servidor los llama "solicitudes").
class ServicioEventos {
  ServicioEventos(this._api);

  final ClienteApi _api;

  /// `GET /solicitudes`: una página de mis solicitudes (100 es el máximo del servidor).
  Future<Map<String, dynamic>> solicitudes(String tokenAcceso, {required int pagina}) async {
    final respuesta = await _api.get('/solicitudes?per_page=100&page=$pagina', token: tokenAcceso);
    if (respuesta.statusCode == 401) throw const TokenVencido();
    if (const [404, 405, 501, 503].contains(respuesta.statusCode)) throw const FuncionNoDisponible();
    if (respuesta.statusCode != 200) throw Exception('GET /solicitudes respondió ${respuesta.statusCode}');
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }
}
