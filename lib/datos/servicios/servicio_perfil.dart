import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../nucleo/red/cliente_api.dart';
import '../modelos/contrasena_actual_incorrecta.dart';
import '../modelos/demasiados_intentos.dart';
import '../modelos/funcion_no_disponible.dart';
import '../modelos/token_vencido.dart';

/// Endpoints del perfil propio y de la ayuda.
class ServicioPerfil {
  ServicioPerfil(this._api);

  final ClienteApi _api;

  /// `GET /auth/perfil`.
  Future<Map<String, dynamic>> perfil(String tokenAcceso) async =>
      _cuerpo(await _api.get('/auth/perfil', token: tokenAcceso));

  /// `PUT /auth/perfil`: solo el teléfono es editable (RF-07). Responde el perfil completo.
  Future<Map<String, dynamic>> guardarTelefono(String tokenAcceso, String telefono) async =>
      _cuerpo(await _api.put('/auth/perfil', cuerpo: {'telefono': telefono}, token: tokenAcceso));

  /// `POST /auth/password`: el servidor cierra las demás sesiones y conserva esta.
  Future<void> cambiarContrasena(String tokenAcceso, {required String actual, required String nueva}) async {
    final respuesta = await _api.post(
      '/auth/password',
      cuerpo: {'password_actual': actual, 'password': nueva, 'password_confirmation': nueva},
      token: tokenAcceso,
    );
    if (respuesta.statusCode == 429) throw const DemasiadosIntentos();
    if (respuesta.statusCode == 422) {
      final errores = (jsonDecode(respuesta.body) as Map<String, dynamic>)['errors'] as Map<String, dynamic>?;
      if (errores?.containsKey('password_actual') ?? false) throw const ContrasenaActualIncorrecta();
    }
    _cuerpo(respuesta);
  }

  /// `GET /ayuda`.
  Future<Map<String, dynamic>> ayuda(String tokenAcceso) async =>
      _cuerpo(await _api.get('/ayuda', token: tokenAcceso));

  Map<String, dynamic> _cuerpo(http.Response respuesta) {
    if (respuesta.statusCode == 401) throw const TokenVencido();
    if (const {404, 405, 501, 503}.contains(respuesta.statusCode)) throw const FuncionNoDisponible();
    if (respuesta.statusCode != 200) throw http.ClientException('Respuesta ${respuesta.statusCode} del perfil');
    // En UTF-8 aunque el servidor no lo declare, para no estropear los acentos.
    return jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
  }
}
