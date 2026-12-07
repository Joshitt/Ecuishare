import 'dart:convert';

import '../../nucleo/red/cliente_api.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/solicitud_rechazada.dart';
import '../modelos/token_vencido.dart';

/// Endpoints de eventos (el servidor los llama "solicitudes").
class ServicioEventos {
  ServicioEventos(this._api);

  final ClienteApi _api;

  /// `GET /solicitudes`: una página de mis solicitudes (100 es el máximo del servidor).
  Future<Map<String, dynamic>> solicitudes(String tokenAcceso, {required int pagina}) =>
      _consultar('/solicitudes?per_page=100&page=$pagina', tokenAcceso);

  /// `GET /solicitudes/{id}`: una solicitud con sus áreas y artículos.
  Future<Map<String, dynamic>> solicitud(String tokenAcceso, int id) => _consultar('/solicitudes/$id', tokenAcceso);

  /// `POST /solicitudes`: registra un evento, que queda pendiente de aprobación.
  Future<void> registrar(String tokenAcceso, Map<String, dynamic> cuerpo, {required String clave}) async {
    final respuesta = await _api.post(
      '/solicitudes',
      cuerpo: cuerpo,
      token: tokenAcceso,
      idempotencia: clave,
      // Registrar aparta el inventario: tarda más que una consulta.
      espera: const Duration(seconds: 20),
    );
    if (respuesta.statusCode != 201) _fallar('/solicitudes', respuesta.statusCode, respuesta.body);
  }

  /// `POST /solicitudes/{id}/cancelaciones`: total, o de las unidades indicadas.
  Future<void> cancelar(String tokenAcceso, int id, Map<String, dynamic> cuerpo, {required String clave}) async {
    final ruta = '/solicitudes/$id/cancelaciones';
    final respuesta = await _api.post(
      ruta,
      cuerpo: cuerpo,
      token: tokenAcceso,
      idempotencia: clave,
      // Libera inventario y avisa a los encargados: tarda más que una consulta.
      espera: const Duration(seconds: 20),
    );
    if (respuesta.statusCode != 201) _fallar(ruta, respuesta.statusCode, respuesta.body);
  }

  /// `POST /solicitudes/{id}/continuar`: seguir con lo que queda del evento.
  Future<void> continuar(String tokenAcceso, int id, Map<String, dynamic> cuerpo, {required String clave}) async {
    final ruta = '/solicitudes/$id/continuar';
    final respuesta = await _api.post(ruta, cuerpo: cuerpo, token: tokenAcceso, idempotencia: clave);
    if (respuesta.statusCode != 200) _fallar(ruta, respuesta.statusCode, respuesta.body);
  }

  /// `POST /solicitudes/reparto`: de qué área saldría cada renglón, sin registrar ni apartar.
  Future<Map<String, dynamic>> reparto(String tokenAcceso, Map<String, dynamic> cuerpo) async {
    final respuesta = await _api.post('/solicitudes/reparto', cuerpo: cuerpo, token: tokenAcceso);
    if (respuesta.statusCode != 200) _fallar('/solicitudes/reparto', respuesta.statusCode, respuesta.body);
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  Never _fallar(String ruta, int codigo, String cuerpo) {
    if (codigo == 401) throw const TokenVencido();
    if (const [403, 409, 422].contains(codigo)) throw SolicitudRechazada(_aviso(cuerpo));
    if (const [404, 405, 501, 503].contains(codigo)) throw const FuncionNoDisponible();
    throw Exception('POST $ruta respondió $codigo');
  }

  /// En las validaciones el motivo está en los detalles, no en el mensaje general.
  String _aviso(String cuerpo) {
    final error = (jsonDecode(cuerpo) as Map<String, dynamic>)['error'] as Map<String, dynamic>;
    final detalles = error['detalles'];
    if (error['codigo'] == 'VALIDACION' && detalles is Map && detalles.isNotEmpty) {
      return (detalles.values.first as List).first as String;
    }
    return error['mensaje'] as String;
  }

  Future<Map<String, dynamic>> _consultar(String ruta, String tokenAcceso) async {
    final respuesta = await _api.get(ruta, token: tokenAcceso);
    if (respuesta.statusCode == 401) throw const TokenVencido();
    if (const [404, 405, 501, 503].contains(respuesta.statusCode)) throw const FuncionNoDisponible();
    if (respuesta.statusCode != 200) throw Exception('GET $ruta respondió ${respuesta.statusCode}');
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }
}
