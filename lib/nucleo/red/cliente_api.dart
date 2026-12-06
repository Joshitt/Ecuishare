import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/configuracion.dart';

/// ★ ÚNICO punto de salida HTTP de la app. Arma la URL con el servidor del
/// entorno (`config/entornos/*.json`), así cambiar de servidor no toca código.
class ClienteApi {
  ClienteApi({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  Uri _url(String ruta) => Uri.parse('${Configuracion.urlServidor}${Configuracion.rutaApi}$ruta');

  /// GET a `<servidor>/api/v1<ruta>`. Con [token] agrega `Authorization: Bearer`.
  /// Lanza excepción si no hay red o vence [espera].
  Future<http.Response> get(
    String ruta, {
    String? token,
    Duration espera = const Duration(seconds: 5),
  }) {
    final cabeceras = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return _cliente.get(_url(ruta), headers: cabeceras).timeout(espera);
  }

  /// POST con [cuerpo] como JSON a `<servidor>/api/v1<ruta>`.
  Future<http.Response> post(
    String ruta, {
    required Map<String, dynamic> cuerpo,
    Duration espera = const Duration(seconds: 5),
  }) {
    return _cliente
        .post(
          _url(ruta),
          headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
          body: jsonEncode(cuerpo),
        )
        .timeout(espera);
  }
}
