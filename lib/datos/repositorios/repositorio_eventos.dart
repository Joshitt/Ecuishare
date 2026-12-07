import '../modelos/detalle_evento.dart';
import '../modelos/evento.dart';
import '../modelos/nueva_solicitud.dart';
import '../servicios/servicio_eventos.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioEventos {
  /// Todos los eventos del solicitante (RF-43).
  Future<List<Evento>> misEventos();
}

abstract class RepositorioDetalleEvento {
  /// Todo lo pedido en un evento propio (RF-43.3).
  Future<DetalleEvento> detalle(int id);
}

abstract class RepositorioNuevaSolicitud {
  /// Envía un evento a aprobación (RF-59). Con la misma [clave] no se registra dos veces.
  Future<void> registrar(NuevaSolicitud solicitud, {required String clave});
}

class RepositorioEventosApi implements RepositorioEventos, RepositorioDetalleEvento, RepositorioNuevaSolicitud {
  RepositorioEventosApi(this._servicio, this._sesion);

  final ServicioEventos _servicio;
  final RepositorioSesion _sesion;

  /// El servidor no separa próximos de pasados, así que se piden todas las páginas.
  @override
  Future<List<Evento>> misEventos() async {
    final eventos = <Evento>[];
    var pagina = 1;
    int ultima;
    do {
      final json = await _sesion.conAcceso((token) => _servicio.solicitudes(token, pagina: pagina));
      eventos.addAll((json['data'] as List).cast<Map<String, dynamic>>().map(Evento.fromJson));
      ultima = (json['meta'] as Map<String, dynamic>)['last_page'] as int;
      pagina++;
    } while (pagina <= ultima);
    return eventos;
  }

  @override
  Future<void> registrar(NuevaSolicitud solicitud, {required String clave}) =>
      _sesion.conAcceso((token) => _servicio.registrar(token, solicitud.toJson(), clave: clave));

  @override
  Future<DetalleEvento> detalle(int id) async {
    final json = await _sesion.conAcceso((token) => _servicio.solicitud(token, id));
    return DetalleEvento.fromJson(json['data'] as Map<String, dynamic>);
  }
}
