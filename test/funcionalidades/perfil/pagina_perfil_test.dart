import 'dart:async';

import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/perfil.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/funcionalidades/perfil/perfil_vm.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_perfil.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _RepositorioFalso implements RepositorioAutenticacion {
  int cierres = 0;

  /// Lo que tarda el cierre; cada prueba lo decide.
  Future<void> Function() alCerrar = () async {};

  @override
  Future<void> cerrarSesion() {
    cierres++;
    return alCerrar();
  }

  @override
  Future<Sesion?> recuperarSesion() => throw UnimplementedError();

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

Widget _pantalla(RepositorioAutenticacion repositorio) => MaterialApp(
      theme: TemaApp.claro,
      home: ChangeNotifierProvider(create: (_) => PerfilVm(repositorio), child: const PaginaPerfil()),
    );

const _marcaLogin = Key('inicio-de-sesion');

// Con enrutador, para comprobar a dónde se navega al salir.
Widget _aplicacion(RepositorioAutenticacion repositorio) {
  final enrutador = GoRouter(initialLocation: '/perfil', routes: [
    GoRoute(
      path: '/perfil',
      builder: (context, state) =>
          ChangeNotifierProvider(create: (_) => PerfilVm(repositorio), child: const PaginaPerfil()),
    ),
    GoRoute(path: Rutas.inicio, builder: (context, state) => const Scaffold(key: _marcaLogin)),
  ]);
  return MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador);
}

Finder _enElCuadro(String texto) => find.descendant(of: find.byType(AlertDialog), matching: find.text(texto));

const _lucia = Perfil(nombre: 'Lucía', apellidos: 'Ramírez', correo: 'lucia@correo.com');

class _Perfil implements RepositorioPerfil {
  _Perfil([this.fallos = 0, this.error]);

  /// Cuántas veces falla antes de responder.
  int fallos;
  final Exception? error;

  @override
  Future<Perfil> miPerfil() async {
    if (fallos-- > 0) throw error ?? Exception('sin red');
    return _lucia;
  }
}

class _Eventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => [
        for (var i = 0; i < 3; i++)
          Evento(
            id: i,
            nombre: 'Evento',
            lugar: '',
            inicio: DateTime(2100),
            fin: DateTime(2100),
            devolucion: DateTime(2100),
            estado: EstadoEvento.confirmado,
          ),
      ];
}

PerfilVm _vm({RepositorioPerfil? perfil, int avisos = 2}) => PerfilVm(
      _RepositorioFalso(),
      perfil: perfil ?? _Perfil(),
      eventos: _Eventos(),
      contarAvisos: () async => avisos,
    );

Future<void> _abrir(WidgetTester tester, PerfilVm vm) async {
  await tester.pumpWidget(MaterialApp(
    theme: TemaApp.claro,
    home: ChangeNotifierProvider(create: (_) => vm, child: const PaginaPerfil()),
  ));
  await tester.pumpAndSettle();
}

void main() {
  // Ventana con forma de teléfono: en la de omisión (apaisada) el botón queda fuera de vista.
  setUp(() {
    final vista = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    vista
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 900);
    addTearDown(vista.reset);
  });

  testWidgets('muestra el encabezado y la cuenta con sus iniciales y conteos', (tester) async {
    await _abrir(tester, _vm());

    for (final texto in [
      TextosApp.tuCuenta,
      TextosApp.perfil,
      TextosApp.subtituloPerfil,
      'LR',
      'Lucía Ramírez',
      'lucia@correo.com',
      TextosApp.eventosProximos,
      TextosApp.avisosNuevos,
      '3',
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
    expect(find.text('2'), findsNWidgets(2)); // la tarjeta y la insignia de Notificaciones
  });

  testWidgets('sin avisos nuevos Notificaciones no lleva insignia', (tester) async {
    await _abrir(tester, _vm(avisos: 0));

    expect(find.text('0'), findsOneWidget); // solo el de la tarjeta
  });

  testWidgets('cada opción abre su pantalla', (tester) async {
    final enrutador = GoRouter(initialLocation: '/perfil', routes: [
      GoRoute(
        path: '/perfil',
        builder: (context, state) => ChangeNotifierProvider(create: (_) => _vm(), child: const PaginaPerfil()),
      ),
      for (final ruta in [Rutas.informacionPersonal, Rutas.seguridad, Rutas.ayuda])
        GoRoute(path: ruta, builder: (context, state) => Scaffold(body: Text(ruta))),
    ]);
    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
    await tester.pumpAndSettle();

    for (final (opcion, ruta) in [
      (TextosApp.informacionPersonal, Rutas.informacionPersonal),
      (TextosApp.seguridad, Rutas.seguridad),
      (TextosApp.ayudaSoporte, Rutas.ayuda),
    ]) {
      await tester.tap(find.text(opcion));
      await tester.pumpAndSettle();
      expect(find.text(ruta), findsOneWidget, reason: opcion);
      enrutador.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('si el perfil no carga hay Reintentar y se puede cerrar sesión', (tester) async {
    await _abrir(tester, _vm(perfil: _Perfil(1)));

    expect(find.text(TextosApp.cerrarSesion), findsOneWidget);
    await tester.tap(find.text(TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text('Lucía Ramírez'), findsOneWidget);
  });

  testWidgets('con la sesión vencida lleva al inicio de sesión', (tester) async {
    final enrutador = GoRouter(initialLocation: '/perfil', routes: [
      GoRoute(
        path: '/perfil',
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => _vm(perfil: _Perfil(1, const SesionVencida())),
          child: const PaginaPerfil(),
        ),
      ),
      GoRoute(path: Rutas.inicio, builder: (context, state) => const Scaffold(key: _marcaLogin)),
    ]);
    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
    await tester.pumpAndSettle();

    expect(find.byKey(_marcaLogin), findsOneWidget);
  });

  testWidgets('Cerrar sesión pide confirmación y Cancelar deja en Perfil sin cerrar nada', (tester) async {
    final repositorio = _RepositorioFalso();
    await tester.pumpWidget(_pantalla(repositorio));

    await tester.tap(find.text(TextosApp.cerrarSesion));
    await tester.pumpAndSettle();

    expect(_enElCuadro(TextosApp.confirmarCierreSesion), findsOneWidget); // criterio 1
    expect(_enElCuadro(TextosApp.cancelar), findsOneWidget);
    expect(_enElCuadro(TextosApp.cerrarSesion), findsOneWidget);

    await tester.tap(_enElCuadro(TextosApp.cancelar));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(PaginaPerfil), findsOneWidget);
    expect(repositorio.cierres, 0);
  });

  testWidgets('al confirmar muestra la carga, no admite otro toque y lleva al inicio de sesión', (tester) async {
    final respuesta = Completer<void>();
    final repositorio = _RepositorioFalso()..alCerrar = () => respuesta.future;
    await tester.pumpWidget(_aplicacion(repositorio));
    await tester.tap(find.text(TextosApp.cerrarSesion));
    await tester.pumpAndSettle();

    await tester.tap(_enElCuadro(TextosApp.cerrarSesion));
    // Sin `pumpAndSettle`: el indicador de carga nunca se detiene.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed, isNull);
    expect(find.byKey(_marcaLogin), findsNothing);

    respuesta.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(_marcaLogin), findsOneWidget); // criterios 2 y 3
    expect(repositorio.cierres, 1);
  });
}
