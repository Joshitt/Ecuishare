import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../nucleo/red/cliente_api.dart';
import '../modelos/credenciales_incorrectas.dart';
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
    if (respuesta.statusCode == 429) {
      final segundos = int.tryParse(respuesta.headers['retry-after'] ?? '');
      throw DemasiadosIntentos(espera: segundos == null ? null : Duration(seconds: segundos));
    }
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }

  // El servidor responde 404 con este código cuando el dominio del correo no existe (RF-04.2).
  // Se mira el código y no solo el 404, para no confundirlo con un endpoint inexistente.
  bool _esDominioNoRegistrado(http.Response respuesta) {
    if (respuesta.statusCode != 404) return false;
    final error = (jsonDecode(respuesta.body) as Map<String, dynamic>)['error'] as Map<String, dynamic>?;
    return error?['codigo'] == 'DOMINIO_NO_REGISTRADO';
  }

  /// `GET /auth/perfil`: el login no trae el nombre, por eso se pide aparte.
  Future<Map<String, dynamic>> perfil(String tokenAcceso) async {
    final respuesta = await _api.get('/auth/perfil', token: tokenAcceso);
    return jsonDecode(respuesta.body) as Map<String, dynamic>;
  }
}
