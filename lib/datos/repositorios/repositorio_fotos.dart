import 'dart:typed_data';

import '../servicios/servicio_fotos.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioFotos {
  /// La imagen de un artículo, o `null` si no se pudo obtener. Nunca falla:
  /// una foto que no llega no debe estorbar para pedir el recurso.
  Future<Uint8List?> foto(String fotoUrl);
}

class RepositorioFotosApi implements RepositorioFotos {
  RepositorioFotosApi(this._servicio, this._sesion);

  final ServicioFotos _servicio;
  final RepositorioSesion _sesion;

  /// Solo en memoria y mientras dure la creación del evento: así una foto que se
  /// cambie en la web se ve la siguiente vez.
  final _guardadas = <String, Future<Uint8List?>>{};

  @override
  Future<Uint8List?> foto(String fotoUrl) => _guardadas[fotoUrl] ??= _descargar(fotoUrl);

  Future<Uint8List?> _descargar(String fotoUrl) async {
    Uint8List? imagen;
    try {
      imagen = await _sesion.conAcceso((token) => _servicio.foto(token, fotoUrl));
    } on Object {
      imagen = null;
    }
    if (imagen == null) _guardadas.removeWhere((url, _) => url == fotoUrl);
    return imagen;
  }
}
