import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/mis_eventos_vm.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/tarjeta_evento.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/colores.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _RepositorioFalso implements RepositorioEventos {
  _RepositorioFalso(this.alPedir);

  Future<List<Evento>> Function() alPedir;

  @override
  Future<List<Evento>> misEventos() => alPedir();
}

Evento _evento(String nombre, DateTime inicio, {EstadoEvento estado = EstadoEvento.confirmado, String lugar = 'Sala'}) =>
    Evento(
      id: nombre.hashCode,
      nombre: nombre,
      lugar: lugar,
      inicio: inicio,
      fin: inicio.add(const Duration(hours: 4)),
      devolucion: inicio.add(const Duration(hours: 5)),
      estado: estado,
    );

Widget _conVm(RepositorioEventos repositorio) => ChangeNotifierProvider(
      create: (_) => MisEventosVm(repositorio, reloj: () => DateTime(2026, 11, 20)),
      child: const PaginaMisEventos(nombre: 'Lucía'),
    );

/// Abre la pantalla en una superficie alta, para que se dibujen todas las tarjetas.
Future<void> _abrir(WidgetTester tester, RepositorioEventos repositorio) async {
  tester.view.physicalSize = const Size(600, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: TemaApp.claro, home: _conVm(repositorio)));
  await tester.pumpAndSettle();
}

Finder _tarjetaDe(String texto) => find.ancestor(of: find.text(texto), matching: find.byType(TarjetaEvento));

Finder _enTarjeta(String nombre, String texto) => find.descendant(of: _tarjetaDe(nombre), matching: find.text(texto));

void main() {
  testWidgets('muestra las pestañas, el próximo destacado y los datos de cada evento', (tester) async {
    await _abrir(
      tester,
      _RepositorioFalso(() async => [
            _evento('Feria de ciencias', DateTime(2026, 12, 3, 9), lugar: 'Patio'),
            _evento('Encuentro de innovación', DateTime(2026, 11, 26, 10), lugar: 'Espacio Central · Sala 01'),
            _evento('Taller pasado', DateTime(2026, 11, 5, 8), estado: EstadoEvento.devuelto),
          ]),
    );

    expect(find.text(TextosApp.saludo('Lucía')), findsOneWidget);
    expect(find.text(TextosApp.subtituloMisEventos), findsOneWidget);
    expect(find.text('Próximos (2)'), findsOneWidget);
    expect(find.text(TextosApp.pasados), findsOneWidget);
    expect(find.text('Taller pasado'), findsNothing);

    // El más cercano va primero y destacado.
    expect(find.text(TextosApp.tuProximoEvento), findsOneWidget);
    expect(_enTarjeta('Encuentro de innovación', TextosApp.tuProximoEvento), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Encuentro de innovación')).dy,
      lessThan(tester.getTopLeft(find.text('Feria de ciencias')).dy),
    );
    for (final texto in ['CONFIRMADO', '26', 'NOV', 'Jue, 26 nov · 10:00–14:00', 'Espacio Central · Sala 01']) {
      expect(_enTarjeta('Encuentro de innovación', texto), findsOneWidget, reason: texto);
    }
    for (final texto in ['CONFIRMADO', '3', 'DIC', 'Jue, 3 dic · 09:00–13:00', 'Patio']) {
      expect(_enTarjeta('Feria de ciencias', texto), findsOneWidget, reason: texto);
    }

    await tester.tap(find.text(TextosApp.pasados));
    await tester.pumpAndSettle();

    expect(find.text('Taller pasado'), findsOneWidget);
    expect(find.text('Encuentro de innovación'), findsNothing);
    expect(find.text(TextosApp.tuProximoEvento), findsNothing);
  });

  testWidgets('un evento de varios días muestra cuándo empieza y cuándo termina', (tester) async {
    await _abrir(
      tester,
      _RepositorioFalso(() async => [
            Evento(
              id: 1,
              nombre: 'Congreso',
              lugar: 'Auditorio',
              inicio: DateTime(2026, 11, 26, 10),
              fin: DateTime(2026, 11, 27, 14),
              devolucion: DateTime(2026, 11, 27, 15),
              estado: EstadoEvento.confirmado,
            ),
          ]),
    );

    expect(find.text('Jue, 26 nov · 10:00 – Vie, 27 nov · 14:00'), findsOneWidget);
  });

  testWidgets('cada estado tiene su etiqueta y su color', (tester) async {
    const proximos = {
      EstadoEvento.pendiente: (TextosApp.estadoPendiente, ColoresApp.advertencia),
      EstadoEvento.enArbitraje: (TextosApp.estadoEnArbitraje, ColoresApp.advertencia),
      EstadoEvento.confirmado: (TextosApp.estadoConfirmado, ColoresApp.exito),
      EstadoEvento.enPrestamo: (TextosApp.estadoEnPrestamo, ColoresApp.exito),
    };
    const pasados = {
      EstadoEvento.devuelto: (TextosApp.estadoDevuelto, ColoresApp.neutro),
      EstadoEvento.cancelado: (TextosApp.estadoCancelado, ColoresApp.error),
      EstadoEvento.rechazado: (TextosApp.estadoRechazado, ColoresApp.error),
      EstadoEvento.expirado: (TextosApp.estadoExpirado, ColoresApp.error),
      EstadoEvento.noRecogido: (TextosApp.estadoNoRecogido, ColoresApp.error),
    };
    await _abrir(
      tester,
      _RepositorioFalso(() async => [
            for (final estado in EstadoEvento.values) _evento(estado.name, DateTime(2026, 12, 1), estado: estado),
          ]),
    );

    void comprobar(Map<EstadoEvento, (String, Color)> esperados) {
      for (final MapEntry(key: estado, value: (texto, color)) in esperados.entries) {
        final etiqueta = _enTarjeta(estado.name, texto.toUpperCase());
        expect(etiqueta, findsOneWidget, reason: texto);
        final fondo = tester.widget<Container>(find.ancestor(of: etiqueta, matching: find.byType(Container)).first);
        expect((fondo.decoration! as BoxDecoration).color, color, reason: texto);
      }
    }

    comprobar(proximos);
    await tester.tap(find.text(TextosApp.pasados));
    await tester.pumpAndSettle();
    comprobar(pasados);
  });

  testWidgets('sin eventos muestra el estado vacío, sin pestañas', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => []));

    expect(find.text(TextosApp.sinEventosTitulo), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
  });

  testWidgets('sin eventos la tarjeta ofrece "Añadir evento" y no hay "+" junto al título', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => []));

    expect(find.widgetWithText(FilledButton, TextosApp.anadirEvento), findsOneWidget);
    expect(find.byTooltip(TextosApp.anadirEvento), findsNothing);
  });

  testWidgets('con eventos solo pasados, Próximos queda en cero y vacío', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => [_evento('Viejo', DateTime(2026, 11, 1))]));

    expect(find.text('Próximos (0)'), findsOneWidget);
    expect(find.text(TextosApp.sinEventosTitulo), findsOneWidget);
  });

  testWidgets('con eventos solo próximos, Pasados avisa que no hay', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => [_evento('Nuevo', DateTime(2026, 12, 1))]));

    await tester.tap(find.text(TextosApp.pasados));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.sinEventosPasados), findsOneWidget);
  });

  testWidgets('si falla la carga muestra el aviso, y "Reintentar" vuelve a cargar', (tester) async {
    final repositorio = _RepositorioFalso(() async => throw Exception('sin red'));
    await _abrir(tester, repositorio);

    expect(find.text(TextosApp.errorConexion), findsOneWidget);
    expect(find.text(TextosApp.sinEventosTitulo), findsNothing);

    repositorio.alPedir = () async => [_evento('Nuevo', DateTime(2026, 12, 1))];
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo'), findsOneWidget);
    expect(find.text(TextosApp.errorConexion), findsNothing);
  });

  testWidgets('si el servidor no ofrece la consulta, lo dice', (tester) async {
    await _abrir(tester, _RepositorioFalso(() async => throw const FuncionNoDisponible()));

    expect(find.text(TextosApp.funcionNoDisponible), findsOneWidget);
  });

  testWidgets('si la sesión ya no se puede renovar, va al inicio de sesión', (tester) async {
    const marcaLogin = Key('inicio-de-sesion');
    final enrutador = GoRouter(initialLocation: Rutas.misEventos, routes: [
      GoRoute(
        path: Rutas.misEventos,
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

  testWidgets('al deslizar hacia abajo trae el estado nuevo y conserva la pestaña', (tester) async {
    final repositorio = _RepositorioFalso(
      () async => [_evento('Taller', DateTime(2026, 11, 1), estado: EstadoEvento.devuelto)],
    );
    await _abrir(tester, repositorio);
    await tester.tap(find.text(TextosApp.pasados));
    await tester.pumpAndSettle();

    repositorio.alPedir = () async => [_evento('Taller', DateTime(2026, 11, 1), estado: EstadoEvento.rechazado)];
    await tester.fling(find.text('Taller'), const Offset(0, 900), 1000);
    await tester.pumpAndSettle();

    expect(_enTarjeta('Taller', TextosApp.estadoRechazado.toUpperCase()), findsOneWidget);
  });

  testWidgets('al volver a la app se actualiza el estado; si falla, la lista se queda', (tester) async {
    final repositorio = _RepositorioFalso(
      () async => [_evento('Feria', DateTime(2026, 12, 1), estado: EstadoEvento.pendiente)],
    );
    await _abrir(tester, repositorio);

    Future<void> volver() async {
      for (final estado in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(estado);
      }
      await tester.pumpAndSettle();
    }

    repositorio.alPedir = () async => [_evento('Feria', DateTime(2026, 12, 1))];
    await volver();
    expect(_enTarjeta('Feria', TextosApp.estadoConfirmado.toUpperCase()), findsOneWidget);

    repositorio.alPedir = () async => throw Exception('sin red');
    await volver();
    expect(find.text('Feria'), findsOneWidget);
    expect(find.text(TextosApp.errorConexion), findsNothing);
  });

  testWidgets('al regresar del detalle se actualiza el estado', (tester) async {
    final repositorio = _RepositorioFalso(
      () async => [_evento('Feria', DateTime(2026, 12, 1), estado: EstadoEvento.pendiente)],
    );
    final enrutador = GoRouter(initialLocation: Rutas.misEventos, routes: [
      GoRoute(path: Rutas.misEventos, builder: (context, state) => _conVm(repositorio)),
      GoRoute(path: Rutas.detalleEvento, builder: (context, state) => Scaffold(appBar: AppBar())),
    ]);
    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Feria'));
    await tester.pumpAndSettle();
    repositorio.alPedir = () async => [_evento('Feria', DateTime(2026, 12, 1))];
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(_enTarjeta('Feria', TextosApp.estadoConfirmado.toUpperCase()), findsOneWidget);
  });

  testWidgets('mientras se mira, los estados se actualizan solos', (tester) async {
    final repositorio = _RepositorioFalso(
      () async => [_evento('Feria', DateTime(2026, 12, 1), estado: EstadoEvento.pendiente)],
    );
    await _abrir(tester, repositorio);

    repositorio.alPedir = () async => [_evento('Feria', DateTime(2026, 12, 1))];
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    expect(_enTarjeta('Feria', TextosApp.estadoConfirmado.toUpperCase()), findsOneWidget);
  });

  testWidgets('con la app en segundo plano no se consulta al servidor', (tester) async {
    var consultas = 0;
    await _abrir(
      tester,
      _RepositorioFalso(() async {
        consultas++;
        return [_evento('Feria', DateTime(2026, 12, 1))];
      }),
    );
    for (final estado in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }

    await tester.pump(const Duration(seconds: 30));

    expect(consultas, 1);
    for (final estado in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pumpAndSettle();
  });
}
