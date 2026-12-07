import '../modelos/area_asignada.dart';
import '../modelos/detalle_evento.dart';
import '../modelos/espacio_no_disponible.dart';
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

abstract class RepositorioCancelaciones {
  /// Sin [unidades] cancela todo el evento (RF-84). Con la misma [clave] no se cancela dos veces.
  Future<void> cancelar(
    int id, {
    required String motivo,
    ({int ocupacionId, int cantidad})? unidades,
    required String clave,
  });
}

abstract class RepositorioDecisiones {
  /// Sigue con lo que queda después de [cambios] (RF-47). Con la misma [clave] no se registra dos veces.
  Future<void> continuar(int id, {required List<int> cambios, required String clave});
}

abstract class RepositorioNuevaSolicitud {
  /// Envía un evento a aprobación (RF-59). Con la misma [clave] no se registra dos veces.
  Future<void> registrar(NuevaSolicitud solicitud, {required String clave});

  /// De qué áreas saldría cada uno de los elegidos, en su orden y sin registrar nada (RF-39).
  /// Si no alcanza, las áreas suman menos de lo pedido (RF-67); sin espacio, [EspacioNoDisponible].
  Future<List<List<AreaAsignada>>> reparto(NuevaSolicitud solicitud);
}

class RepositorioEventosApi
    implements
        RepositorioEventos,
        RepositorioDetalleEvento,
        RepositorioNuevaSolicitud,
        RepositorioCancelaciones,
        RepositorioDecisiones {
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
  Future<List<List<AreaAsignada>>> reparto(NuevaSolicitud solicitud) async {
    final cuerpo = {...solicitud.toJsonReparto(), 'parcial': true};
    final json = await _sesion.conAcceso((token) => _servicio.reparto(token, cuerpo));
    final areas = [
      for (final renglon in (json['data'] as List).cast<Map<String, dynamic>>())
        (renglon['areas'] as List).cast<Map<String, dynamic>>().map(AreaAsignada.fromJson).toList(),
    ];
    // El primer renglón es el espacio, que no se muestra con los recursos.
    if (areas.first.isEmpty) throw const EspacioNoDisponible();
    return areas.sublist(1);
  }

  @override
  Future<DetalleEvento> detalle(int id) async {
    final json = await _sesion.conAcceso((token) => _servicio.solicitud(token, id));
    return DetalleEvento.fromJson(
      json['data'] as Map<String, dynamic>,
      cancelacion: json['cancelacion'] as Map<String, dynamic>?,
      porDecidir: json['por_decidir'] as List?,
    );
  }

  @override
  Future<void> continuar(int id, {required List<int> cambios, required String clave}) =>
      _sesion.conAcceso((token) => _servicio.continuar(token, id, {'cancelaciones': cambios}, clave: clave));

  @override
  Future<void> cancelar(
    int id, {
    required String motivo,
    ({int ocupacionId, int cantidad})? unidades,
    required String clave,
  }) {
    final cuerpo = {
      'es_total': unidades == null,
      'motivo': motivo,
      if (unidades != null)
        'ocupaciones': [
          {'ocupacion_id': unidades.ocupacionId, 'cantidad': unidades.cantidad},
        ],
    };
    return _sesion.conAcceso((token) => _servicio.cancelar(token, id, cuerpo, clave: clave));
  }
}
