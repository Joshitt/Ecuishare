import 'dart:async';
import 'dart:io';

import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/repositorios/repositorio_recuperacion.dart';
import 'package:app/funcionalidades/autenticacion/restablecer_contrasena_vm.dart';
import 'package:app/funcionalidades/autenticacion/vistas/pagina_restablecer_contrasena.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _RepositorioFalso implements RepositorioRecuperacion {
  _RepositorioFalso({this.alPedir});

  final Future<void> Function()? alPedir;

  @override
  Future<void> pedirEnlace(String correo) async => alPedir?.call();
}

Widget _pantalla(RepositorioRecuperacion repositorio) => MaterialApp(
      theme: TemaApp.claro,
      home: ChangeNotifierProvider(
        create: (_) => RestablecerContrasenaVm(repositorio),
        child: const PaginaRestablecerContrasena(),
      ),
    );

Future<void> _escribirCorreo(WidgetTester tester, String correo) async {
  await tester.enterText(find.widgetWithText(TextFormField, TextosApp.correo), correo);
  await tester.pump();
}

bool _botonHabilitado(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.enviarEnlace)).onPressed != null;

void main() {
  testWidgets('"Enviar enlace" está deshabilitado hasta que el correo sea válido', (tester) async {
    await tester.pumpWidget(_pantalla(_RepositorioFalso()));
    expect(_botonHabilitado(tester), isFalse);

    await _escribirCorreo(tester, 'ana@alfa');
    expect(_botonHabilitado(tester), isFalse);

    await _escribirCorreo(tester, 'ana@alfa.ecuishare-demo.test');
    expect(_botonHabilitado(tester), isTrue);
  });

  testWidgets('mientras envía, el campo y el botón quedan bloqueados', (tester) async {
    final respuesta = Completer<void>();
    await tester.pumpWidget(_pantalla(_RepositorioFalso(alPedir: () => respuesta.future)));
    await _escribirCorreo(tester, 'ana@alfa.ecuishare-demo.test');

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(tester.widget<TextFormField>(find.byType(TextFormField)).enabled, isFalse);

    respuesta.complete();
    await tester.pumpAndSettle();
    expect(find.text(TextosApp.enlaceEnviado), findsOneWidget);
  });

  const fallos = <String, (Exception, String)>{
    'con demasiados intentos': (DemasiadosIntentos(), TextosApp.demasiadosIntentos),
    'sin la función en el servidor': (FuncionNoDisponible(), TextosApp.funcionNoDisponible),
    'sin red': (SocketException('sin red'), TextosApp.errorConexion),
  };

  fallos.forEach((caso, fallo) {
    testWidgets('$caso muestra su mensaje y permite reintentar', (tester) async {
      await tester.pumpWidget(_pantalla(_RepositorioFalso(alPedir: () async => throw fallo.$1)));
      await _escribirCorreo(tester, 'ana@alfa.ecuishare-demo.test');

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.text(fallo.$2), findsOneWidget);
      expect(find.text(TextosApp.enlaceEnviado), findsNothing);
      expect(_botonHabilitado(tester), isTrue);
    });
  });
}
