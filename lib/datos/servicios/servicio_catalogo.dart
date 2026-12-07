import 'dart:convert';

import '../../nucleo/red/cliente_api.dart';
import '../modelos/fecha_servidor.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/intervalo_rechazado.dart';
import '../modelos/token_vencido.dart';

/// Endpoints del catálogo (el servidor lo llama "artículos").
class ServicioCatalogo {
  ServicioCatalogo(this._api);

  final ClienteApi _api;

  /// `GET /articulos`: una página del catálogo entre [desde] y [hasta] (50 es el máximo del servidor).
  Future<Map<String, dynamic>> articulos(
    String tokenAcceso, {
    required DateTime desde,
    required DateTime hasta,
    required int pagina,
    bool agrupado = false,
  }) async {
    final ruta = '/articulos?desde=${fechaServidor(desde)}&hasta=${fechaServidor(hasta)}&per_page=50&page=$pagina'
        '${agrupado ? '&agrupado=1' : ''}';
    final respuesta = await _api.get(ruta, token: tokenAcceso);
    if (respuesta.statusCode == 401) throw const TokenVencido();
    if (respuesta.statusCode == 422) throw const IntervaloRechazado();
    if (const [404, 405, 501, 503].contains(respuesta.statusCode)) throw const FuncionNoDisponible();
    if (respuesta.statusCode != 200) throw Exception('GET $ruta respondió ${respuesta.statusCode}');
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }
}
