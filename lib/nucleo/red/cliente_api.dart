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

  /// POST a `<servidor>/api/v1<ruta>`. [cuerpo] se envía como JSON; con [token]
  /// agrega `Authorization: Bearer`; con [idempotencia], `Idempotency-Key`.
  Future<http.Response> post(
    String ruta, {
    Map<String, dynamic>? cuerpo,
    String? token,
    String? idempotencia,
    Duration espera = const Duration(seconds: 5),
  }) {
    final cabeceras = {
      'Accept': 'application/json',
      'Idempotency-Key': ?idempotencia,
      if (cuerpo != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return _cliente
        .post(_url(ruta), headers: cabeceras, body: cuerpo == null ? null : jsonEncode(cuerpo))
        .timeout(espera);
  }

  /// PUT a `<servidor>/api/v1<ruta>` con [cuerpo] como JSON.
  Future<http.Response> put(
    String ruta, {
    required Map<String, dynamic> cuerpo,
    String? token,
    Duration espera = const Duration(seconds: 5),
  }) {
    final cabeceras = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return _cliente.put(_url(ruta), headers: cabeceras, body: jsonEncode(cuerpo)).timeout(espera);
  }

  /// PATCH sin cuerpo a `<servidor>/api/v1<ruta>`.
  Future<http.Response> patch(String ruta, {String? token, Duration espera = const Duration(seconds: 5)}) {
    final cabeceras = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return _cliente.patch(_url(ruta), headers: cabeceras).timeout(espera);
  }
}
