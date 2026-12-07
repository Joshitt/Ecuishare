import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../nucleo/red/cliente_api.dart';
import '../modelos/credenciales_incorrectas.dart';
import '../modelos/cuenta_no_activa.dart';
import '../modelos/demasiados_intentos.dart';

/// Endpoints de autenticación. Devuelve el JSON tal cual; el repositorio lo convierte a modelos.
class ServicioAutenticacion {
  ServicioAutenticacion(this._api);

  final ClienteApi _api;

  /// `POST /auth/login`.
  Future<Map<String, dynamic>> login(String correo, String contrasena) async {
    final respuesta = await _api.post('/auth/login', cuerpo: {'email': correo, 'password': contrasena});
    if (respuesta.statusCode == 401 || _esDominioNoRegistrado(respuesta)) {
      throw const CredencialesIncorrectas();
    }
    if (respuesta.statusCode == 403) {
      final error = _error(respuesta);
      if (error?['codigo'] == 'CORREO_NO_VERIFICADO' || error?['codigo'] == 'CUENTA_EN_REVISION') {
        throw CuentaNoActiva(error!['mensaje'] as String);
      }
    }
    if (respuesta.statusCode == 429) {
      final segundos = int.tryParse(respuesta.headers['retry-after'] ?? '');
      throw DemasiadosIntentos(espera: segundos == null ? null : Duration(seconds: segundos));
    }
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  // El servidor responde 404 con este código cuando el dominio del correo no existe (RF-04.2).
  // Se mira el código y no solo el 404, para no confundirlo con un endpoint inexistente.
  bool _esDominioNoRegistrado(http.Response respuesta) =>
      respuesta.statusCode == 404 && _error(respuesta)?['codigo'] == 'DOMINIO_NO_REGISTRADO';

  /// El objeto `error` del formato común de errores del servidor, si lo trae.
  Map<String, dynamic>? _error(http.Response respuesta) =>
      (jsonDecode(respuesta.body) as Map<String, dynamic>)['error'] as Map<String, dynamic>?;

  /// `POST /auth/refresh`: el token de renovación va como Bearer y sirve una sola vez.
  /// Responde igual que el login, con un par nuevo. Devuelve `null` si el servidor
  /// rechaza la sesión: 401 (vencida o usada) o 403 (institución sin servicio).
  Future<Map<String, dynamic>?> renovar(String tokenRenovacion) async {
    final respuesta = await _api.post('/auth/refresh', token: tokenRenovacion);
    if (respuesta.statusCode == 401 || respuesta.statusCode == 403) return null;
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  /// `POST /auth/logout`: invalida el par completo. Se manda el token de renovación
  /// porque el de acceso vence a los 15 minutos.
  Future<void> cerrar(String tokenRenovacion) => _api.post('/auth/logout', token: tokenRenovacion);

  /// `GET /auth/perfil`: el login no trae el nombre, por eso se pide aparte.
  Future<Map<String, dynamic>> perfil(String tokenAcceso) async {
    final respuesta = await _api.get('/auth/perfil', token: tokenAcceso);
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }
}
