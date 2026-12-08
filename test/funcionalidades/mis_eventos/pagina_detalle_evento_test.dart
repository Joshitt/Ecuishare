import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/detalle_evento_vm.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_detalle_evento.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _RepositorioFalso implements RepositorioDetalleEvento {
  _RepositorioFalso(this.alPedir);

  Future<DetalleEvento> Function() alPedir;

  @override
  Future<DetalleEvento> detalle(int id) => alPedir();
}

DetalleEvento _detalle({String lugar = 'Sala 01', String? justificacion = 'Actividad del semestre'}) => DetalleEvento(
      evento: Evento(
        id: 12,
        nombre: 'Encuentro de innovación',
        lugar: lugar,
        inicio: DateTime(2026, 11, 26, 10),
        fin: DateTime(2026, 11, 26, 14),
        devolucion: DateTime(2026, 11, 26, 15),
        estado: EstadoEvento.pendiente,
      ),
      objetivo: 'Compartir proyectos',
      justificacion: justificacion,
      recogida: DateTime(2026, 11, 26, 9),
      partes: const [
        ParteEvento(area: 'Audiovisuales', estado: EstadoEvento.confirmado, articulos: [
          ArticuloEvento(
            ocupacionId: 1,
            nombre: 'Proyector',
            esEspacio: false,
            unidades: 2,
            estado: EstadoUnidades.reservado,
            entregadas: 0,
          ),
          ArticuloEvento(
            ocupacionId: 2,
            nombre: 'Proyector',
            esEspacio: false,
            unidades: 1,
            estado: EstadoUnidades.cancelado,
            entregadas: 0,
          ),
        ]),
        ParteEvento(area: 'Espacios', estado: EstadoEvento.rechazado, motivoRechazo: 'Hay examen', articulos: [
          ArticuloEvento(
            ocupacionId: 3,
            nombre: 'Auditorio',
            esEspacio: true,
            unidades: 1,
            estado: EstadoUnidades.rechazado,
            entregadas: 0,
          ),
        ]),
      ],
    );

Widget _conVm(RepositorioDetalleEvento repositorio) => ChangeNotifierProvider(
      create: (_) => DetalleEventoVm(repositorio, 12),
      child: const PaginaDetalleEvento(),
    );

/// Abre la pantalla en una superficie alta, para que se dibuje todo.
Future<void> _abrir(WidgetTester tester, RepositorioDetalleEvento repositorio) async {
  tester.view.physicalSize = const Size(600, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: TemaApp.claro, home: _conVm(repositorio)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra los datos del evento', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => _detalle()));

    for (final texto in [
      TextosApp.detalleEvento,
      'Encuentro de innovación',
      'PENDIENTE',
      'Compartir proyectos',
      'Actividad del semestre',
      'Sala 01',
      'Jue, 26 nov · 10:00–14:00',
      'Jue, 26 nov · 09:00',
      'Jue, 26 nov · 15:00',
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
  });

  testWidgets('muestra cada área con su estado, sus artículos y cuál es el espacio', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => _detalle()));

    for (final texto in [
      TextosApp.loQuePediste,
      'Audiovisuales',
      'CONFIRMADO',
      'Espacios',
      'RECHAZADO',
      TextosApp.motivoRechazo('Hay examen'),
      'Auditorio',
      TextosApp.espacio,
      '2 unidades · Reservado',
      '1 unidad · Cancelado',
      '1 unidad · Rechazado',
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
    expect(find.text('Proyector'), findsNWidgets(2));
  });

  testWidgets('sin lugar ni justificación, no muestra esos datos', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => _detalle(lugar: '', justificacion: null)));

    expect(find.text(TextosApp.lugarEvento), findsNothing);
    expect(find.text(TextosApp.justificacion), findsNothing);
    expect(find.text(TextosApp.objetivo), findsOneWidget);
  });

  testWidgets('si falla la carga muestra el aviso, y "Reintentar" vuelve a cargar', (tester) async {
    final repositorio = _RepositorioFalso(() async => throw Exception('sin red'));
    await _abrir(tester, repositorio);

    expect(find.text(TextosApp.errorConexion), findsOneWidget);

    repositorio.alPedir = () async => _detalle();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text('Encuentro de innovación'), findsOneWidget);
    expect(find.text(TextosApp.errorConexion), findsNothing);
  });

  testWidgets('si la sesión ya no se puede renovar, va al inicio de sesión', (tester) async {
    const marcaLogin = Key('inicio-de-sesion');
    final enrutador = GoRouter(initialLocation: Rutas.detalleDe(12), routes: [
      GoRoute(
        path: Rutas.detalleEvento,
        builder: (context, state) => _conVm(_RepositorioFalso(() async => throw const SesionVencida())),
      ),
      GoRoute(path: Rutas.inicio, builder: (context, state) => const Scaffold(key: marcaLogin)),
    ]);

    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
    // Sin `pumpAndSettle` mientras gira el indicador de carga.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(marcaLogin), findsOneWidget);
  });
}
