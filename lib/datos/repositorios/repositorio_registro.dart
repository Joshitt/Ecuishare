import '../modelos/datos_registro.dart';
import '../servicios/servicio_registro.dart';

abstract class RepositorioRegistro {
  /// Crea la cuenta, que queda pendiente de confirmar el correo y de recibir nivel.
  Future<void> registrar(DatosRegistro datos);
}

class RepositorioRegistroApi implements RepositorioRegistro {
  RepositorioRegistroApi(this._servicio);

  final ServicioRegistro _servicio;

  @override
  Future<void> registrar(DatosRegistro datos) => _servicio.registrar(datos);
}
