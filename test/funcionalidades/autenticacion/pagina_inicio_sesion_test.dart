import 'dart:async';

import 'package:app/compartido/widgets/aviso_linea.dart';
import 'package:app/compartido/widgets/campo_texto_app.dart';
import 'package:app/datos/modelos/credenciales_incorrectas.dart';
import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/autenticacion/inicio_sesion_vm.dart';
import 'package:app/funcionalidades/autenticacion/vistas/pagina_inicio_sesion.dart';
import 'package:app/funcionalidades/mis_eventos/mis_eventos_vm.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import 'package:app/nucleo/iconos.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/colores.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => [];
}

class _RepositorioFalso implements RepositorioAutenticacion {
  _RepositorioFalso({this.fallo});

  /// Si no es `null`, el inicio de sesión falla con este error.
  final Exception? fallo;

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion?> recuperarSesion() async => null;

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) async {
    final error = fallo;
    if (error != null) throw error;
    return const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');
  }
}

/// Nunca responde: deja la pantalla en "cargando".
class _RepositorioSinRespuesta extends _RepositorioFalso {
  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => Completer<Sesion>().future;
}

/// El campo cuya etiqueta es [etiqueta].
Finder _campo(String etiqueta) => find.widgetWithText(CampoTextoApp, etiqueta);

Future<void> _enviarDatos(WidgetTester tester) async {
  await tester.enterText(_campo(TextosApp.correoElectronico), 'nadie@alfa.ecuishare-demo.test');
  await tester.enterText(_campo(TextosApp.contrasena), 'incorrecta1');
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
  await tester.pumpAndSettle();
}

/// Color del borde que se está viendo en el campo, según su estado.
Color _colorDelBorde(WidgetTester tester, String etiqueta) {
  final decorador = tester.widget<InputDecorator>(
    find.descendant(of: _campo(etiqueta), matching: find.byType(InputDecorator)),
  );
  final d = decorador.decoration;
  final borde = d.error != null || d.errorText != null
      ? (decorador.isFocused ? d.focusedErrorBorder : d.errorBorder)
      : (decorador.isFocused ? d.focusedBorder : d.enabledBorder);
  return (borde! as OutlineInputBorder).borderSide.color;
}

Widget _pantalla({Exception? fallo, RepositorioAutenticacion? repositorio}) => MaterialApp(
      theme: TemaApp.claro,
      home: ChangeNotifierProvider(
        create: (_) => InicioSesionVm(repositorio ?? _RepositorioFalso(fallo: fallo)),
        child: const PaginaInicioSesion(),
      ),
    );

// Enrutador mínimo de la prueba: el cableado real de producción llega con el almacén cifrado (2c).
Widget _aplicacion() {
  final enrutador = GoRouter(routes: [
    GoRoute(
      path: Rutas.inicio,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => InicioSesionVm(_RepositorioFalso()),
        child: const PaginaInicioSesion(),
      ),
    ),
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
  // Ventana con forma de teléfono: en la de omisión (apaisada) el botón queda fuera de vista.
  setUp(() {
    final vista = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    vista
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 900);
    addTearDown(vista.reset);
  });

  testWidgets('con credenciales correctas abre Mis eventos con el saludo', (tester) async {
    await tester.pumpWidget(_aplicacion());

    await tester.enterText(_campo(TextosApp.correoElectronico), 'usuario@alfa.ecuishare-demo.test');
    await tester.enterText(_campo(TextosApp.contrasena), '12345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    await tester.pumpAndSettle();

    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget); // criterio 1
    expect(find.text(TextosApp.sinEventosTitulo), findsOneWidget);
    expect(find.text(TextosApp.iniciarSesion), findsNothing);
  });

  testWidgets('con credenciales incorrectas muestra el mensaje genérico y sigue en el inicio de sesión', (tester) async {
    await tester.pumpWidget(_pantalla(fallo: const CredencialesIncorrectas()));

    await tester.enterText(_campo(TextosApp.correoElectronico), 'nadie@alfa.ecuishare-demo.test');
    await tester.enterText(_campo(TextosApp.contrasena), 'incorrecta1');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.credencialesIncorrectas), findsOneWidget); // criterio 2
    expect(find.text(TextosApp.iniciarSesion), findsOneWidget);
  });

  testWidgets('con demasiados intentos avisa y deja el botón deshabilitado hasta que pasa el tiempo', (tester) async {
    await tester.pumpWidget(_pantalla(fallo: const DemasiadosIntentos(espera: Duration(seconds: 47))));
    FilledButton boton() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));

    await tester.enterText(_campo(TextosApp.correoElectronico), 'usuario@alfa.ecuishare-demo.test');
    await tester.enterText(_campo(TextosApp.contrasena), '12345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    await tester.pump();

    expect(find.text(TextosApp.demasiadosIntentos), findsOneWidget); // criterio 3
    expect(boton().onPressed, isNull);

    await tester.pump(const Duration(seconds: 47));
    expect(boton().onPressed, isNotNull);
  });

  testWidgets('muestra correo, contraseña con ojo y el botón deshabilitado', (tester) async {
    await tester.pumpWidget(_pantalla());

    expect(find.text(TextosApp.correoElectronico), findsOneWidget);
    expect(find.text(TextosApp.contrasena), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is FaIcon && w.icon == IconosApp.mostrar.data),
      findsOneWidget,
    );

    final boton = tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    expect(boton.onPressed, isNull);
  });

  testWidgets('al enviar se ve el indicador en el botón y los campos quedan bloqueados', (tester) async {
    await tester.pumpWidget(_pantalla(repositorio: _RepositorioSinRespuesta()));
    await tester.enterText(find.byType(TextFormField).first, 'usuario@alfa.ecuishare-demo.test');
    await tester.enterText(find.byType(TextFormField).last, '12345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    await tester.pump();

    final indicador = find.descendant(of: find.byType(FilledButton), matching: find.byType(CircularProgressIndicator));
    expect(indicador, findsOneWidget);
    expect(tester.widget<CircularProgressIndicator>(indicador).color, ColoresApp.sobreColor);
    final boton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(boton.onPressed, isNull);
    expect(boton.style?.backgroundColor?.resolve({WidgetState.disabled}), ColoresApp.primario);
    expect(tester.widgetList<TextField>(find.byType(TextField)).map((c) => c.enabled), everyElement(isFalse));
  });

  testWidgets('con pantalla baja y teclado abierto se llega al botón sin desbordes', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_pantalla());

    await tester.showKeyboard(find.byType(TextFormField).last);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Se desplaza sola: el botón queda por encima del teclado sin arrastrar.
    expect(tester.getBottomLeft(find.byType(FilledButton)).dy, lessThanOrEqualTo(340));
    expect(find.byType(FilledButton).hitTestable(), findsOneWidget);
  });

  testWidgets('muestra la marca, la tarjeta de bienvenida, el título y el subtítulo', (tester) async {
    await tester.pumpWidget(_pantalla());

    for (final texto in [
      TextosApp.nombreApp,
      TextosApp.lema,
      TextosApp.bienvenida,
      TextosApp.holaDeNuevo,
      TextosApp.subtituloInicio,
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
  });

  testWidgets('los campos tienen su etiqueta encima y su texto de ejemplo', (tester) async {
    await tester.pumpWidget(_pantalla());

    for (final (etiqueta, ejemplo) in [
      (TextosApp.correoElectronico, TextosApp.sugerenciaCorreo),
      (TextosApp.contrasena, TextosApp.sugerenciaContrasenaInicio),
    ]) {
      final campo = find.descendant(of: _campo(etiqueta), matching: find.byType(InputDecorator));
      expect(tester.getBottomLeft(find.text(etiqueta)).dy, lessThan(tester.getTopLeft(campo).dy), reason: etiqueta);
      expect(find.descendant(of: campo, matching: find.text(ejemplo)), findsOneWidget);
      expect(tester.getSize(campo).height, 56);
    }
  });

  testWidgets('con credenciales incorrectas el mensaje va bajo la contraseña y ambos campos se marcan', (tester) async {
    await tester.pumpWidget(_pantalla(fallo: const CredencialesIncorrectas()));
    await _enviarDatos(tester);

    expect(
      find.descendant(of: _campo(TextosApp.contrasena), matching: find.text(TextosApp.credencialesIncorrectas)),
      findsOneWidget,
    );
    expect(find.byType(AvisoLinea), findsNothing);
    for (final etiqueta in [TextosApp.correoElectronico, TextosApp.contrasena]) {
      expect(_colorDelBorde(tester, etiqueta), ColoresApp.error, reason: etiqueta);
    }
  });

  testWidgets('un correo mal escrito muestra su aviso al salir del campo', (tester) async {
    await tester.pumpWidget(_pantalla());

    await tester.enterText(_campo(TextosApp.correoElectronico), 'usuario-sin-arroba');
    await tester.pump();
    expect(find.text(TextosApp.errorCorreo), findsNothing); // todavía está escribiendo

    await tester.showKeyboard(find.descendant(of: _campo(TextosApp.contrasena), matching: find.byType(TextFormField)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _campo(TextosApp.correoElectronico), matching: find.text(TextosApp.errorCorreo)),
      findsOneWidget,
    );
  });

  testWidgets('al volver a escribir desaparece el aviso de correo mal escrito', (tester) async {
    await tester.pumpWidget(_pantalla());
    await tester.enterText(_campo(TextosApp.correoElectronico), 'usuario-sin-arroba');
    await tester.showKeyboard(find.descendant(of: _campo(TextosApp.contrasena), matching: find.byType(TextFormField)));
    await tester.pumpAndSettle();

    await tester.enterText(_campo(TextosApp.correoElectronico), 'usuario@alfa');
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.errorCorreo), findsNothing);
  });

  for (final etiqueta in [TextosApp.correoElectronico, TextosApp.contrasena]) {
    testWidgets('al volver a escribir en "$etiqueta" desaparece el error de credenciales', (tester) async {
      await tester.pumpWidget(_pantalla(fallo: const CredencialesIncorrectas()));
      await _enviarDatos(tester);

      await tester.enterText(_campo(etiqueta), 'otro@alfa.ecuishare-demo.test');
      await tester.pumpAndSettle();

      expect(find.text(TextosApp.credencialesIncorrectas), findsNothing);
      expect(_colorDelBorde(tester, TextosApp.correoElectronico), isNot(ColoresApp.error));
    });
  }

  testWidgets('durante el bloqueo por intentos el aviso sigue aunque se escriba', (tester) async {
    await tester.pumpWidget(_pantalla(fallo: const DemasiadosIntentos(espera: Duration(seconds: 47))));
    await _enviarDatos(tester);

    await tester.enterText(_campo(TextosApp.contrasena), 'otra-clave-1');
    await tester.pump();

    expect(find.text(TextosApp.demasiadosIntentos), findsOneWidget);
    await tester.pump(const Duration(seconds: 47));
  });

  testWidgets('el pie pregunta si aún no hay cuenta y "Crear cuenta" abre el registro', (tester) async {
    // La fuente de las pruebas es mucho más ancha que Roboto: con 400 el pie se partiría.
    tester.view.physicalSize = const Size(600, 900);
    final enrutador = GoRouter(routes: [
      GoRoute(
        path: Rutas.inicio,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => InicioSesionVm(_RepositorioFalso()),
          child: const PaginaInicioSesion(),
        ),
      ),
      GoRoute(path: Rutas.crearCuenta, builder: (context, state) => const Text('registro')),
    ]);
    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));

    final pregunta = tester.getCenter(find.text(TextosApp.noTienesCuenta));
    final enlace = tester.getCenter(find.widgetWithText(TextButton, TextosApp.crearCuenta));
    expect(enlace.dy, moreOrLessEquals(pregunta.dy, epsilon: 2)); // en la misma línea

    await tester.tap(find.widgetWithText(TextButton, TextosApp.crearCuenta));
    await tester.pumpAndSettle();
    expect(find.text('registro'), findsOneWidget);
  });

  testWidgets('el nombre se ve como el logotipo de la web: grande, grueso, junto y marino', (tester) async {
    await tester.pumpWidget(_pantalla());

    final estilo = tester.widget<Text>(find.text(TextosApp.nombreApp)).style!;
    final titulo = tester.widget<Text>(find.text(TextosApp.holaDeNuevo)).style!;
    expect(estilo.fontSize, greaterThan(titulo.fontSize!)); // manda sobre el título
    expect(estilo.fontWeight, FontWeight.w700);
    expect(estilo.letterSpacing, lessThan(0));
    expect(estilo.color, ColoresApp.primario);
  });

  testWidgets('junto al nombre está el icono de la marca, blanco sobre un cuadro marino', (tester) async {
    await tester.pumpWidget(_pantalla());

    final icono = find.byWidgetPredicate((w) => w is FaIcon && w.icon == IconosApp.marca.data);
    expect(tester.widget<FaIcon>(icono).color, ColoresApp.sobreColor);
    final cuadro = tester.widget<Container>(find.ancestor(of: icono, matching: find.byType(Container)).first);
    expect((cuadro.decoration! as BoxDecoration).color, ColoresApp.primario);

    final nombre = find.text(TextosApp.nombreApp);
    expect(tester.getTopRight(icono).dx, lessThan(tester.getTopLeft(nombre).dx)); // a su izquierda
    expect(tester.getCenter(icono).dy, moreOrLessEquals(tester.getCenter(nombre).dy, epsilon: 2));
  });
}
