import 'package:app/compartido/widgets/campo_texto_app.dart';
import 'package:app/datos/modelos/datos_registro.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_registro.dart';
import 'package:app/funcionalidades/autenticacion/vistas/pagina_crear_cuenta.dart';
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

class _RegistroFalso implements RepositorioRegistro {
  @override
  Future<void> registrar(DatosRegistro datos) async {}
}

Future<void> _tocar(WidgetTester tester, Finder objetivo) async {
  await tester.ensureVisible(objetivo);
  await tester.tap(objetivo);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('"Crear cuenta" abre el formulario y al volver se conserva el correo', (tester) async {
    await tester.pumpWidget(MaterialApp.router(
      theme: TemaApp.claro,
      routerConfig: crearEnrutador(autenticacion: _SinSesion(), registro: _RegistroFalso()),
    ));
    // Sin `pumpAndSettle` hasta salir del arranque, que tiene un indicador sin fin.
    await tester.pump();
    await tester.pumpAndSettle();
    const correo = 'ana@alfa.ecuishare-demo.test';
    await tester.enterText(find.widgetWithText(CampoTextoApp, TextosApp.correoElectronico), correo);

    // Las dos formas de volver: la flecha y el enlace del pie.
    for (final volver in [find.byTooltip(TextosApp.volver), find.widgetWithText(TextButton, TextosApp.iniciarSesion)]) {
      await _tocar(tester, find.widgetWithText(TextButton, TextosApp.crearCuenta));
      expect(find.byType(PaginaCrearCuenta), findsOneWidget);
      expect(find.text(TextosApp.creaTuCuenta), findsOneWidget);

      await _tocar(tester, volver);
      expect(find.byType(PaginaCrearCuenta), findsNothing);
      expect(find.text(correo), findsOneWidget);
    }
  });
}
