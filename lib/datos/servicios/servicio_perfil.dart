import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../nucleo/red/cliente_api.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/token_vencido.dart';

/// Endpoint del perfil propio.
class ServicioPerfil {
  ServicioPerfil(this._api);

  final ClienteApi _api;

  /// `GET /auth/perfil`.
  Future<Map<String, dynamic>> perfil(String tokenAcceso) async {
    final respuesta = await _api.get('/auth/perfil', token: tokenAcceso);
    if (respuesta.statusCode == 401) throw const TokenVencido();
    if (const {404, 405, 501, 503}.contains(respuesta.statusCode)) throw const FuncionNoDisponible();
    if (respuesta.statusCode != 200) throw http.ClientException('Respuesta ${respuesta.statusCode} del perfil');
    // En UTF-8 aunque el servidor no lo declare, para no estropear los acentos.
    return jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
  }
}
