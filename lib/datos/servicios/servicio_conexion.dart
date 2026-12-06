import '../../nucleo/red/cliente_api.dart';

/// Endpoint usado solo para comprobar que el servidor responde.
class ServicioConexion {
  ServicioConexion(this._api);

  final ClienteApi _api;

  /// Devuelve el código HTTP de un endpoint protegido, sin enviar token:
  /// 401 significa "el servidor y la API están arriba".
  Future<int> codigoDeLaApi() async => (await _api.get('/articulos')).statusCode;
}
