import 'dart:typed_data';

import '../../nucleo/config/configuracion.dart';
import '../../nucleo/red/cliente_api.dart';
import '../modelos/token_vencido.dart';

/// Fotografías de los artículos: son privadas y se piden con el token (SC-006).
class ServicioFotos {
  ServicioFotos(this._api);

  final ClienteApi _api;

  /// [fotoUrl] es el `foto_url` del catálogo, relativo al servidor (`/api/v1/…`).
  /// `null` si no hay imagen que mostrar.
  Future<Uint8List?> foto(String tokenAcceso, String fotoUrl) async {
    // Solo direcciones de la propia API: el token no sale a ningún otro sitio.
    if (!fotoUrl.startsWith('${Configuracion.rutaApi}/')) return null;
    final respuesta = await _api.get(
      fotoUrl.substring(Configuracion.rutaApi.length),
      token: tokenAcceso,
      // Puede pesar hasta 5 MiB.
      espera: const Duration(seconds: 20),
    );
    if (respuesta.statusCode == 401) throw const TokenVencido();
    return respuesta.statusCode == 200 ? respuesta.bodyBytes : null;
  }
}
