import 'dart:convert';

import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/espacio_no_disponible.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/nueva_solicitud.dart';
import 'package:app/datos/modelos/recurso.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_catalogo.dart';
import 'package:app/datos/servicios/servicio_eventos.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _AlmacenFalso implements AlmacenTokens {
  @override
  Future<String?> leerAcceso() async => 'acceso-1';

  @override
  Future<String?> leerRenovacion() async => 'renovacion-1';

  @override
  Future<void> borrar() async {}

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {}
}

http.Response _json(Object cuerpo, [int codigo = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      codigo,
      headers: {'content-type': 'application/json'},
    );

/// Un elemento de `data` de `GET /articulos?agrupado=1`.
Map<String, dynamic> _fila(int id, String nombre, {String tipo = 'diferenciada', String de = 'equipo', int libres = 1}) => {
      'id': id,
      'nombre': nombre,
      'numero_inventario': tipo == 'homogenea' ? null : 'INV-$id',
      'categoria_id': 7,
      'categoria': 'Audiovisual',
      'caracteristicas': tipo == 'homogenea' ? null : 'Full HD',
      'tipo': tipo,
      'tipo_categoria': de,
      'libres': libres,
      'areas': [
        {'id': 3, 'nombre': 'Logística', 'libres': libres},
      ],
    };

RepositorioSesion _sesion(ClienteApi api) => RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso());

RepositorioCatalogoApi _catalogo(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioCatalogoApi(ServicioCatalogo(api), _sesion(api));
}

RepositorioEventosApi _eventos(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioEventosApi(ServicioEventos(api), _sesion(api));
}

const _silla = Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 10);
const _camara = Recurso(id: 5, nombre: 'Cámara', categoriaId: 7, porCantidad: false, libres: 1);

final _solicitud = NuevaSolicitud(
  nombre: 'Encuentro',
  objetivo: 'Compartir proyectos',
  justificacion: 'Fin de semestre',
  inicio: DateTime.utc(2026, 12, 10, 16),
  fin: DateTime.utc(2026, 12, 10, 18),
  recogida: DateTime.utc(2026, 12, 10, 15),
  devolucion: DateTime.utc(2026, 12, 10, 19),
  espacio: const Espacio(id: 1, nombre: 'Sala 01', categoriaId: 2),
  elegidos: const [Eleccion(_silla, 4), Eleccion(_camara, 1)],
);

void main() {
  test('pide el catálogo agrupado y se queda con el equipo y material libres', () async {
    final catalogo = _catalogo((peticion) async {
      expect(peticion.url.queryParameters['agrupado'], '1');
      return _json({
        'data': [
          _fila(1, 'Cámara'),
          _fila(2, 'Auditorio', de: 'espacio'),
          _fila(3, 'Proyector', libres: 0),
          _fila(4, 'Silla', tipo: 'homogenea', de: 'material', libres: 10),
        ],
        'meta': {'last_page': 1},
      });
    });

    final recursos = await catalogo.recursosDisponibles(DateTime(2026, 12, 10, 9), DateTime(2026, 12, 10, 13));

    expect(recursos.map((r) => (r.nombre, r.porCantidad, r.libres)), [('Cámara', false, 1), ('Silla', true, 10)]);
    expect((recursos.first.numeroInventario, recursos.first.caracteristicas), ('INV-1', 'Full HD'));
    expect(recursos.last.tipo, TipoRecurso.material);
    expect(recursos.last.areas.map((a) => (a.id, a.nombre, a.libres)), [(3, 'Logística', 10)]);
  });

  test('el recurso agrupado trae los números de inventario de sus artículos', () async {
    final catalogo = _catalogo((_) async => _json({
          'data': [
            _fila(4, 'Silla', tipo: 'homogenea', libres: 10)..['numeros_inventario'] = ['INV-4', 'INV-8'],
          ],
          'meta': {'last_page': 1},
        }));

    final recursos = await catalogo.recursosDisponibles(DateTime(2026), DateTime(2027));

    expect(recursos.single.numerosInventario, ['INV-4', 'INV-8']);
  });

  test('un servidor que no agrupa deja la función como no disponible', () async {
    final catalogo = _catalogo((_) async => _json({
          'data': [_fila(1, 'Cámara')..remove('areas')],
          'meta': {'last_page': 1},
        }));

    await expectLater(catalogo.recursosDisponibles(DateTime(2026), DateTime(2027)), throwsA(isA<FuncionNoDisponible>()));
  });

  test('registra el evento con el espacio y lo elegido, con su clave de idempotencia', () async {
    late http.Request enviada;
    final eventos = _eventos((peticion) async {
      enviada = peticion;
      return _json({'data': {'id': 1}}, 201);
    });

    await eventos.registrar(_solicitud, clave: 'app-0123456789');

    expect((enviada.method, enviada.url.path.endsWith('/solicitudes')), ('POST', true));
    expect(enviada.headers['Idempotency-Key'], 'app-0123456789');
    expect(enviada.headers['Authorization'], 'Bearer acceso-1');
    expect(jsonDecode(enviada.body), {
      'nombre': 'Encuentro',
      'objetivo': 'Compartir proyectos',
      'justificacion': 'Fin de semestre',
      'lugar': 'Sala 01',
      'fecha_inicio': '2026-12-10T16:00:00Z',
      'fecha_fin': '2026-12-10T18:00:00Z',
      'fecha_recogida': '2026-12-10T15:00:00Z',
      'fecha_devolucion': '2026-12-10T19:00:00Z',
      'renglones': [
        {'categoria_id': 2, 'articulo_id': 1, 'cantidad': 1},
        {'categoria_id': 9, 'nombre': 'Silla', 'cantidad': 4},
        {'categoria_id': 7, 'articulo_id': 5, 'cantidad': 1},
      ],
    });
  });

  test('un rechazo trae el aviso del servidor', () async {
    Future<void> rechaza(int codigo, Object cuerpo, String aviso) => expectLater(
          _eventos((_) async => _json(cuerpo, codigo)).registrar(_solicitud, clave: 'app-0123456789'),
          throwsA(isA<SolicitudRechazada>().having((e) => e.mensaje, 'mensaje', aviso)),
        );

    await rechaza(409, {
      'error': {'codigo': 'SIN_DISPONIBILIDAD', 'mensaje': 'No hay unidades suficientes.', 'detalles': {}},
    }, 'No hay unidades suficientes.');
    await rechaza(422, {
      'error': {
        'codigo': 'VALIDACION',
        'mensaje': 'Revisa los campos marcados',
        'detalles': {
          'solicitante': ['La cuenta requiere un nivel.'],
        },
      },
    }, 'La cuenta requiere un nivel.');
    await rechaza(403, {
      'error': {'codigo': 'USUARIO_BLOQUEADO', 'mensaje': 'Tu cuenta está bloqueada', 'detalles': {}},
    }, 'Tu cuenta está bloqueada');
  });

  test('un fallo del servidor no es un rechazo; una ruta ausente es función no disponible', () async {
    await expectLater(
      _eventos((_) async => http.Response('', 500)).registrar(_solicitud, clave: 'app-0123456789'),
      throwsA(isNot(isA<SolicitudRechazada>())),
    );
    await expectLater(
      _eventos((_) async => http.Response('', 404)).registrar(_solicitud, clave: 'app-0123456789'),
      throwsA(isA<FuncionNoDisponible>()),
    );
  });

  test('consulta el reparto con las fechas y lo elegido, y da las áreas de cada recurso (RF-39)', () async {
    late http.Request enviada;
    final eventos = _eventos((peticion) async {
      enviada = peticion;
      return _json({
        'data': [
          // El primer renglón es el espacio.
          {
            'areas': [
              {'id': 1, 'nombre': 'Auditorios', 'cantidad': 1},
            ],
          },
          {
            'areas': [
              {'id': 3, 'nombre': 'Logística', 'cantidad': 3},
              {'id': 4, 'nombre': 'Sistemas', 'cantidad': 1},
            ],
          },
          {
            'areas': [
              {'id': 4, 'nombre': 'Sistemas', 'cantidad': 1},
            ],
          },
        ],
      });
    });

    final reparto = await eventos.reparto(_solicitud);

    expect((enviada.method, enviada.url.path.endsWith('/solicitudes/reparto')), ('POST', true));
    expect(enviada.headers['Authorization'], 'Bearer acceso-1');
    expect(jsonDecode(enviada.body), {
      'fecha_recogida': '2026-12-10T15:00:00Z',
      'fecha_devolucion': '2026-12-10T19:00:00Z',
      'renglones': [
        {'categoria_id': 2, 'articulo_id': 1, 'cantidad': 1},
        {'categoria_id': 9, 'nombre': 'Silla', 'cantidad': 4},
        {'categoria_id': 7, 'articulo_id': 5, 'cantidad': 1},
      ],
      // RF-67: que informe el faltante en lugar de rechazar.
      'parcial': true,
    });
    expect([
      for (final areas in reparto) [for (final area in areas) (area.nombre, area.cantidad)],
    ], [
      [('Logística', 3), ('Sistemas', 1)],
      [('Sistemas', 1)],
    ]);
  });

  test('un reparto sin unidades para el espacio avisa que ya no está disponible (RF-67)', () async {
    final eventos = _eventos((_) async => _json({
          'data': [
            {'areas': <Object>[]},
          ],
        }));

    await expectLater(eventos.reparto(_solicitud), throwsA(isA<EspacioNoDisponible>()));
  });

  test('con faltante se envía lo pedido y lo aceptado (RF-67)', () {
    expect(const Eleccion(_silla, 5, aceptada: 4).toJson(),
        {'categoria_id': 9, 'nombre': 'Silla', 'cantidad': 5, 'cantidad_aceptada': 4});
  });

  test('un reparto que no alcanza trae el aviso del servidor; sin la ruta es función no disponible', () async {
    await expectLater(
      _eventos((_) async => _json({
            'error': {'codigo': 'SIN_DISPONIBILIDAD', 'mensaje': 'No hay unidades suficientes.', 'detalles': {}},
          }, 409)).reparto(_solicitud),
      throwsA(isA<SolicitudRechazada>().having((e) => e.mensaje, 'mensaje', 'No hay unidades suficientes.')),
    );
    await expectLater(
      _eventos((_) async => http.Response('', 404)).reparto(_solicitud),
      throwsA(isA<FuncionNoDisponible>()),
    );
  });
}
