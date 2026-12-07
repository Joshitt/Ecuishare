import 'dart:async';

import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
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

void main() {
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
