import 'package:http/http.dart' as http;

import '../../nucleo/red/cliente_api.dart';
import '../modelos/demasiados_intentos.dart';
import '../modelos/funcion_no_disponible.dart';

/// Endpoints para restablecer la contraseña (RF-05).
class ServicioRecuperacion {
  ServicioRecuperacion(this._api);

  final ClienteApi _api;

  /// `POST /auth/password/forgot`. Responde igual exista o no la cuenta.
  Future<void> pedirEnlace(String correo) async {
    final respuesta = await _api.post('/auth/password/forgot', cuerpo: {'email': correo});
    switch (respuesta.statusCode) {
      case 200:
        return;
      case 429:
        throw const DemasiadosIntentos();
      case 404 || 405 || 501 || 503:
        throw const FuncionNoDisponible();
      default:
        throw http.ClientException('Enlace no pedido: HTTP ${respuesta.statusCode}');
    }
  }
}
