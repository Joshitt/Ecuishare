import 'dart:async';

import 'package:app/datos/modelos/correo_repetido.dart';
import 'package:app/datos/modelos/datos_registro.dart';
import 'package:app/datos/repositorios/repositorio_registro.dart';
import 'package:app/funcionalidades/autenticacion/crear_cuenta_vm.dart';
import 'package:app/funcionalidades/autenticacion/vistas/pagina_crear_cuenta.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _RepositorioFalso implements RepositorioRegistro {
  _RepositorioFalso({this.alRegistrar});

  final Future<void> Function()? alRegistrar;

  @override
  Future<void> registrar(DatosRegistro datos) async => alRegistrar?.call();
}

Widget _pantalla(RepositorioRegistro repositorio) => MaterialApp(
      theme: TemaApp.claro,
      home: ChangeNotifierProvider(create: (_) => CrearCuentaVm(repositorio), child: const PaginaCrearCuenta()),
    );

/// Escribe en el campo; al hacerlo, el campo que tenía el foco lo pierde.
Future<void> _escribir(WidgetTester tester, String etiqueta, String texto) async {
  final campo = find.widgetWithText(TextFormField, etiqueta);
  await tester.ensureVisible(campo);
  await tester.enterText(campo, texto);
  await tester.pumpAndSettle();
}

bool _botonHabilitado(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.crearCuenta)).onPressed != null;

/// Llena el formulario válido y toca "Crear cuenta".
Future<void> _enviarCompleto(WidgetTester tester) async {
  await _escribir(tester, TextosApp.nombre, 'Ana');
  await _escribir(tester, TextosApp.apellidos, 'López');
  await _escribir(tester, TextosApp.correo, 'ana@alfa.ecuishare-demo.test');
  await _escribir(tester, TextosApp.contrasena, 'abcd1234');
  await _escribir(tester, TextosApp.confirmarContrasena, 'abcd1234');
  await tester.ensureVisible(find.byType(Checkbox));
  await tester.tap(find.byType(Checkbox));
  await tester.pumpAndSettle();
  final boton = find.widgetWithText(FilledButton, TextosApp.crearCuenta);
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pump();
}

void main() {
  testWidgets('los errores se ven bajo su campo y el botón sigue deshabilitado', (tester) async {
    await tester.pumpWidget(_pantalla(_RepositorioFalso()));
    expect(_botonHabilitado(tester), isFalse);

    await _escribir(tester, TextosApp.nombre, '');
    expect(find.text(TextosApp.errorNombre), findsNothing); // aún está en el campo
    await _escribir(tester, TextosApp.apellidos, 'López');
    expect(find.text(TextosApp.errorNombre), findsOneWidget); // criterio 3

    await _escribir(tester, TextosApp.correo, 'ana-sin-arroba');
    await _escribir(tester, TextosApp.contrasena, 'abc');
    expect(find.text(TextosApp.errorCorreo), findsOneWidget);
    await _escribir(tester, TextosApp.confirmarContrasena, 'abd');
    expect(find.text(TextosApp.errorContrasena), findsOneWidget);
    expect(find.text(TextosApp.errorConfirmacion), findsOneWidget);
    expect(_botonHabilitado(tester), isFalse);

    await _escribir(tester, TextosApp.nombre, 'Ana');
    await _escribir(tester, TextosApp.correo, 'ana@alfa.ecuishare-demo.test');
    await _escribir(tester, TextosApp.contrasena, 'abcd1234');
    await _escribir(tester, TextosApp.confirmarContrasena, 'abcd1234');
    expect(_botonHabilitado(tester), isFalse); // falta la casilla

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(_botonHabilitado(tester), isTrue); // el teléfono quedó vacío
  });

  testWidgets('los campos de contraseña no admiten más de 20 caracteres', (tester) async {
    await tester.pumpWidget(_pantalla(_RepositorioFalso()));

    for (final etiqueta in [TextosApp.contrasena, TextosApp.confirmarContrasena]) {
      await _escribir(tester, etiqueta, 'abcd12345678901234567890');

      final campo = find.descendant(of: find.widgetWithText(TextFormField, etiqueta), matching: find.byType(EditableText));
      expect(tester.widget<EditableText>(campo).controller.text, 'abcd1234567890123456', reason: etiqueta);
    }
  });

  testWidgets('al enviar muestra la carga y bloquea los campos', (tester) async {
    final respuesta = Completer<void>();
    await tester.pumpWidget(_pantalla(_RepositorioFalso(alRegistrar: () => respuesta.future)));

    await _enviarCompleto(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widgetList<TextFormField>(find.byType(TextFormField)).map((c) => c.enabled), everyElement(isFalse));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);

    respuesta.completeError(Exception('sin red'));
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(TextosApp.errorConexion), findsOneWidget);
  });

  testWidgets('al crear la cuenta se ve el aviso con "Iniciar sesión", sin el formulario', (tester) async {
    await tester.pumpWidget(_pantalla(_RepositorioFalso()));

    await _enviarCompleto(tester);
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.cuentaCreada), findsOneWidget); // criterio 1
    expect(find.widgetWithText(FilledButton, TextosApp.iniciarSesion), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('con correo repetido muestra el error, sin un enlace extra bajo el campo', (tester) async {
    await tester.pumpWidget(_pantalla(_RepositorioFalso(alRegistrar: () async => throw const CorreoRepetido())));

    await _enviarCompleto(tester);
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.correoYaRegistrado), findsOneWidget); // criterio 2
    // Solo queda el "Iniciar sesión" del pie.
    expect(find.widgetWithText(TextButton, TextosApp.iniciarSesion), findsOneWidget);
    expect(_botonHabilitado(tester), isFalse);
  });

}
