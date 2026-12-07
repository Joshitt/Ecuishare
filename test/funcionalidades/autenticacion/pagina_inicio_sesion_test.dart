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

Widget _pantalla({Exception? fallo}) => MaterialApp(
      theme: TemaApp.claro,
      home: ChangeNotifierProvider(
        create: (_) => InicioSesionVm(_RepositorioFalso(fallo: fallo)),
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
  testWidgets('con credenciales correctas abre Mis eventos con el saludo', (tester) async {
    await tester.pumpWidget(_aplicacion());

    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.correo), 'usuario@alfa.ecuishare-demo.test');
    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.contrasena), '12345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    await tester.pumpAndSettle();

    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget); // criterio 1
    expect(find.text(TextosApp.sinEventosTitulo), findsOneWidget);
    expect(find.text(TextosApp.iniciarSesion), findsNothing);
  });

  testWidgets('con credenciales incorrectas muestra el mensaje genérico y sigue en el inicio de sesión', (tester) async {
    await tester.pumpWidget(_pantalla(fallo: const CredencialesIncorrectas()));

    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.correo), 'nadie@alfa.ecuishare-demo.test');
    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.contrasena), 'incorrecta1');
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

    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.correo), 'usuario@alfa.ecuishare-demo.test');
    await tester.enterText(find.widgetWithText(TextFormField, TextosApp.contrasena), '12345678');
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

    expect(find.text(TextosApp.correo), findsOneWidget);
    expect(find.text(TextosApp.contrasena), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is FaIcon && w.icon == IconosApp.mostrar.data),
      findsOneWidget,
    );

    final boton = tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.iniciarSesion));
    expect(boton.onPressed, isNull);
  });
}
