import 'dart:async';

import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/autenticacion/arranque_vm.dart';
import 'package:app/funcionalidades/autenticacion/vistas/pagina_arranque.dart';
import 'package:app/funcionalidades/mis_eventos/mis_eventos_vm.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => [];
}

class _RepositorioFalso implements RepositorioAutenticacion {
  _RepositorioFalso(this.alRecuperar);

  Future<Sesion?> Function() alRecuperar;

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion?> recuperarSesion() => alRecuperar();

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

const _sesion = Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');
const _marcaLogin = Key('inicio-de-sesion');

// El inicio de sesión se sustituye por una marca: aquí solo importa a dónde se navega.
Widget _aplicacion(RepositorioAutenticacion repositorio) {
  final enrutador = GoRouter(initialLocation: Rutas.arranque, routes: [
    GoRoute(
      path: Rutas.arranque,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ArranqueVm(repositorio),
        child: const PaginaArranque(),
      ),
    ),
    GoRoute(path: Rutas.inicio, builder: (context, state) => const Scaffold(key: _marcaLogin)),
    GoRoute(
      path: Rutas.misEventos,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => MisEventosVm(_SinEventos()),
        child: PaginaMisEventos(nombre: state.extra! as String),
      ),
    ),
  ]);
  return MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador);
}

void main() {
  testWidgets('con sesión muestra la carga y abre Mis eventos sin pasar por el inicio de sesión', (tester) async {
    final respuesta = Completer<Sesion?>();
    await tester.pumpWidget(_aplicacion(_RepositorioFalso(() => respuesta.future)));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(_marcaLogin), findsNothing);

    respuesta.complete(_sesion);
    await tester.pumpAndSettle();

    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget); // criterio 1
    expect(find.byKey(_marcaLogin), findsNothing);
  });

  testWidgets('sin sesión abre el inicio de sesión', (tester) async {
    await tester.pumpWidget(_aplicacion(_RepositorioFalso(() async => null)));
    // Sin `pumpAndSettle`: mientras no navegue, el indicador de carga nunca se detiene.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(_marcaLogin), findsOneWidget); // criterio 2
  });

  testWidgets('con fallo muestra el aviso y Reintentar, que vuelve a intentarlo', (tester) async {
    final repositorio = _RepositorioFalso(() async => throw Exception('sin red'));
    await tester.pumpWidget(_aplicacion(repositorio));
    await tester.pump();
    await tester.pump();

    expect(find.text(TextosApp.errorConexion), findsOneWidget); // criterio 3
    expect(find.byKey(_marcaLogin), findsNothing);

    repositorio.alRecuperar = () async => _sesion;
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget);
  });
}
