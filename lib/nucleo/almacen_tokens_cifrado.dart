import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'almacen_tokens.dart';

/// Guarda los tokens en el almacenamiento cifrado del sistema (Keystore en Android,
/// Keychain en iOS). RF-09. Sin prueba automática: depende del teléfono real.
class AlmacenTokensCifrado implements AlmacenTokens {
  const AlmacenTokensCifrado();

  static const _claveAcceso = 'token_acceso';
  static const _claveRenovacion = 'token_renovacion';
  static const _almacen = FlutterSecureStorage();

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {
    await _almacen.write(key: _claveAcceso, value: acceso);
    await _almacen.write(key: _claveRenovacion, value: renovacion);
  }

  @override
  Future<String?> leerAcceso() => _almacen.read(key: _claveAcceso);

  @override
  Future<String?> leerRenovacion() => _almacen.read(key: _claveRenovacion);

  @override
  Future<void> borrar() async {
    await _almacen.delete(key: _claveAcceso);
    await _almacen.delete(key: _claveRenovacion);
  }
}
