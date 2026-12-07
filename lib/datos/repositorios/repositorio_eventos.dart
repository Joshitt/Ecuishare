import '../modelos/evento.dart';
import '../servicios/servicio_eventos.dart';
import 'repositorio_sesion.dart';

abstract class RepositorioEventos {
  /// Todos los eventos del solicitante (RF-43).
  Future<List<Evento>> misEventos();
}

class RepositorioEventosApi implements RepositorioEventos {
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
}
