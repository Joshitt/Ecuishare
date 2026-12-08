import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_recuperacion.dart';
import 'package:app/funcionalidades/autenticacion/vistas/pagina_restablecer_contrasena.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sin sesión guardada: la app arranca en el inicio de sesión.
class _SinSesion implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async => null;

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

class _RecuperacionFalsa implements RepositorioRecuperacion {
  final pedidos = <String>[];

  @override
  Future<void> pedirEnlace(String correo) async => pedidos.add(correo);
}

Future<void> _tocar(WidgetTester tester, Finder objetivo) async {
  await tester.ensureVisible(objetivo);
  await tester.tap(objetivo);
  await tester.pumpAndSettle();
}

/// Abre la app y deja a la vista el inicio de sesión.
Future<void> _abrirApp(WidgetTester tester, {RepositorioRecuperacion? recuperacion}) async {
  await tester.pumpWidget(MaterialApp.router(
    theme: TemaApp.claro,
    routerConfig: crearEnrutador(autenticacion: _SinSesion(), recuperacion: recuperacion),
  ));
  // Sin `pumpAndSettle` hasta salir del arranque, que tiene un indicador sin fin.
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('"¿Olvidaste tu contraseña?" abre "Restablecer contraseña"', (tester) async {
    await _abrirApp(tester);

    await _tocar(tester, find.widgetWithText(TextButton, TextosApp.olvidasteContrasena));

    expect(find.byType(PaginaRestablecerContrasena), findsOneWidget);
    expect(find.text(TextosApp.restablecerContrasena), findsOneWidget);

    await _tocar(tester, find.byTooltip(TextosApp.volver));
    expect(find.byType(PaginaRestablecerContrasena), findsNothing);
  });

  testWidgets('al enviar se ve el aviso, e "Iniciar sesión" regresa', (tester) async {
    final recuperacion = _RecuperacionFalsa();
    await _abrirApp(tester, recuperacion: recuperacion);
    await _tocar(tester, find.widgetWithText(TextButton, TextosApp.olvidasteContrasena));
    const correo = 'ana@alfa.ecuishare-demo.test';
    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.correo), correo);
    await tester.pump();

    await _tocar(tester, find.widgetWithText(FilledButton, TextosApp.enviarEnlace));

    expect(recuperacion.pedidos, [correo]);
    expect(find.text(TextosApp.enlaceEnviado), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);

    await _tocar(tester, find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    expect(find.byType(PaginaRestablecerContrasena), findsNothing);
  });
}
