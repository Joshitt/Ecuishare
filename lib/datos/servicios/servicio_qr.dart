import 'dart:convert';

import '../../nucleo/red/cliente_api.dart';
import '../modelos/codigo_no_valido.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/solicitud_rechazada.dart';
import '../modelos/token_vencido.dart';

/// Endpoints de los QR de préstamo. El código viaja siempre en el cuerpo: nunca en
/// la URL ni en los mensajes de error.
class ServicioQr {
  ServicioQr(this._api);

  final ClienteApi _api;

  /// `POST /qr/validar`: qué se entrega con este código, sin registrar nada.
  Future<Map<String, dynamic>> validar(String tokenAcceso, String codigo) async {
    final respuesta = await _api.post(
      '/qr/validar',
      cuerpo: {'token': codigo},
      token: tokenAcceso,
      espera: const Duration(seconds: 10),
    );
    if (respuesta.statusCode != 200) _fallar('/qr/validar', respuesta.statusCode, respuesta.body);
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  /// `POST /qr/aceptar`: registra la recepción.
  Future<void> aceptar(String tokenAcceso, String codigo, {required String confirmacion, required String clave}) async {
    final respuesta = await _api.post(
      '/qr/aceptar',
      cuerpo: {'token': codigo, 'confirmacion': confirmacion, 'aceptar': true},
      token: tokenAcceso,
      idempotencia: clave,
      // Mueve inventario y avisa: tarda más que una consulta.
      espera: const Duration(seconds: 20),
    );
    if (respuesta.statusCode != 200) _fallar('/qr/aceptar', respuesta.statusCode, respuesta.body);
  }

  Never _fallar(String ruta, int codigo, String cuerpo) {
    if (codigo == 401) throw const TokenVencido();
    // Aquí 404 es "ese código no existe": también el de un QR reemplazado por otro.
    if (const [404, 410, 422].contains(codigo)) throw const CodigoNoValido();
    if (const [403, 409].contains(codigo)) {
      final error = (jsonDecode(cuerpo) as Map<String, dynamic>)['error'] as Map<String, dynamic>;
      throw SolicitudRechazada(error['mensaje'] as String);
    }
    if (const [405, 501, 503].contains(codigo)) throw const FuncionNoDisponible();
    throw Exception('POST $ruta respondió $codigo');
  }
}
