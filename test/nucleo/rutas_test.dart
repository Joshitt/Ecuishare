import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_perfil.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Con sesión guardada: la app arranca directamente en Mis eventos.
class _RepositorioFalso implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async =>
      const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => [];
}

Future<void> _abrirApp(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp.router(
    theme: TemaApp.claro,
    routerConfig: crearEnrutador(autenticacion: _RepositorioFalso(), eventos: _SinEventos()),
  ));
  await tester.pumpAndSettle();
}

Future<void> _irAPestana(WidgetTester tester, String nombre) async {
  await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(nombre)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('la barra inferior cambia entre Mis eventos y Perfil y conserva el saludo', (tester) async {
    await _abrirApp(tester);
    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget);

    await _irAPestana(tester, TextosApp.perfil);
    expect(find.byType(PaginaPerfil), findsOneWidget);

    await _irAPestana(tester, TextosApp.misEventos);
    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget);
    expect(find.byType(PaginaPerfil), findsNothing);
  });

  testWidgets('tras cerrar sesión, "atrás" no regresa a las pantallas con sesión', (tester) async {
    await _abrirApp(tester);
    await _irAPestana(tester, TextosApp.perfil);
    await tester.tap(find.text(TextosApp.cerrarSesion));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(TextosApp.cerrarSesion)));
    await tester.pumpAndSettle();
    expect(find.text(TextosApp.iniciarSesion), findsOneWidget);

    await tester.binding.handlePopRoute(); // el botón "atrás" de Android
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.iniciarSesion), findsOneWidget);
    expect(find.byType(PaginaPerfil), findsNothing);
    expect(find.byType(PaginaMisEventos), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
