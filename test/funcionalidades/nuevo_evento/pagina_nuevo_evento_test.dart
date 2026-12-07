import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/funcionalidades/nuevo_evento/nuevo_evento_vm.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/campo_seleccion.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/pagina_nuevo_evento.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _CatalogoFalso implements RepositorioCatalogo {
  Future<List<Espacio>> Function() alPedir = () async => const [Espacio(id: 1, nombre: 'Sala 01', area: 'Logística')];

  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) => alPedir();
}

DateTime _dia10(int hora) => DateTime(2026, 12, 10, hora);

/// La fecha que "elige" la persona en el siguiente selector.
DateTime? _siguiente;

Widget _pagina(RepositorioCatalogo catalogo, {bool selectorReal = false}) => ChangeNotifierProvider(
      create: (_) => NuevoEventoVm(catalogo, reloj: () => DateTime(2026, 12, 7, 12)),
      child: selectorReal ? const PaginaNuevoEvento() : PaginaNuevoEvento(elegirFecha: (_, _) async => _siguiente),
    );

Future<void> _abrir(WidgetTester tester, RepositorioCatalogo catalogo, {bool selectorReal = false}) async {
  tester.view.physicalSize = const Size(600, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: TemaApp.claro, home: _pagina(catalogo, selectorReal: selectorReal)));
}

Future<void> _tocar(WidgetTester tester, String etiqueta) async {
  await tester.tap(find.text(etiqueta));
  await tester.pumpAndSettle();
}

/// Toca el campo entero: la etiqueta, ya con valor, queda sobre el borde.
Future<void> _tocarCampo(WidgetTester tester, String etiqueta) async {
  await tester.tap(find.widgetWithText(CampoSeleccion, etiqueta));
  await tester.pumpAndSettle();
}

Future<void> _fecha(WidgetTester tester, String etiqueta, DateTime fecha) async {
  _siguiente = fecha;
  await _tocarCampo(tester, etiqueta);
}

Future<void> _escribir(WidgetTester tester, String etiqueta, String texto) async {
  await tester.enterText(find.widgetWithText(TextField, etiqueta), texto);
  await tester.pump();
}

/// Todo menos el espacio.
Future<void> _llenar(WidgetTester tester) async {
  await _escribir(tester, TextosApp.nombreEvento, 'Encuentro');
  await _escribir(tester, TextosApp.objetivo, 'Compartir proyectos');
  await _escribir(tester, TextosApp.justificacion, 'Fin de semestre');
  await _fecha(tester, TextosApp.inicioEvento, _dia10(10));
  await _fecha(tester, TextosApp.finEvento, _dia10(12));
  await _fecha(tester, TextosApp.recogida, _dia10(9));
  await _fecha(tester, TextosApp.devolucion, _dia10(13));
}

bool _continuarHabilitado(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.continuar)).onPressed != null;

void main() {
  testWidgets('al tocar una fecha se suelta el campo de texto y no vuelve el teclado', (tester) async {
    await _abrir(tester, _CatalogoFalso());
    await tester.showKeyboard(find.widgetWithText(TextField, TextosApp.justificacion));
    expect(tester.testTextInput.isVisible, isTrue);

    await _fecha(tester, TextosApp.inicioEvento, _dia10(10));

    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('el espacio se elige de la lista y entonces "Continuar" se habilita', (tester) async {
    await _abrir(tester, _CatalogoFalso());
    await _llenar(tester);

    expect(find.text('Jue, 10 dic · 10:00'), findsOneWidget);
    expect(_continuarHabilitado(tester), isFalse);
    // Solo tres campos admiten escritura: el lugar no se puede escribir.
    expect(find.byType(TextField), findsNWidgets(3));

    await _tocarCampo(tester, TextosApp.espacio);
    expect(find.text('Logística'), findsOneWidget);
    await _tocar(tester, 'Sala 01');

    expect(find.text('Sala 01'), findsOneWidget);
    expect(_continuarHabilitado(tester), isTrue);
  });

  testWidgets('el espacio que tiene alguien de nivel inferior va marcado "Por prioridad" (RF-92)', (tester) async {
    await _abrir(
      tester,
      _CatalogoFalso()
        ..alPedir = () async => const [
              Espacio(id: 1, nombre: 'Sala 01', area: 'Logística'),
              Espacio(id: 2, nombre: 'Auditorio', porPrioridad: true),
            ],
    );
    await _llenar(tester);
    await _tocarCampo(tester, TextosApp.espacio);

    Finder marcaDe(String sala) => find.descendant(
        of: find.widgetWithText(ListTile, sala), matching: find.text(TextosApp.porPrioridadEtiqueta));
    expect(marcaDe('Auditorio'), findsOneWidget);
    expect(marcaDe('Sala 01'), findsNothing);

    await _tocar(tester, 'Auditorio');
    // Elegido, el formulario lo sigue diciendo.
    expect(find.text(TextosApp.porPrioridadEtiqueta), findsOneWidget);
  });

  testWidgets('las fechas van antes que el espacio, que espera a la recogida y la devolución', (tester) async {
    var consultas = 0;
    await _abrir(tester, _CatalogoFalso()..alPedir = () async {
      consultas++;
      return const [];
    });

    expect(find.text(TextosApp.primeroFechas), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(TextosApp.devolucion)).dy,
      lessThan(tester.getTopLeft(find.text(TextosApp.espacio)).dy),
    );
    await _tocarCampo(tester, TextosApp.espacio);
    expect(consultas, 0);
  });

  testWidgets('cada fecha que falla muestra su error y no deja continuar', (tester) async {
    await _abrir(tester, _CatalogoFalso());
    await _llenar(tester);
    await _tocarCampo(tester, TextosApp.espacio);
    await _tocar(tester, 'Sala 01');

    Future<void> falla(String etiqueta, DateTime mala, DateTime buena, String error) async {
      await _fecha(tester, etiqueta, mala);
      expect(find.text(error), findsOneWidget, reason: error);
      expect(_continuarHabilitado(tester), isFalse, reason: error);
      await _fecha(tester, etiqueta, buena);
      expect(find.text(error), findsNothing, reason: error);
    }

    await falla(TextosApp.inicioEvento, DateTime(2026, 12, 1), _dia10(10), TextosApp.errorInicio);
    await falla(TextosApp.finEvento, _dia10(10), _dia10(12), TextosApp.errorFin);
    await falla(TextosApp.recogida, _dia10(11), _dia10(9), TextosApp.errorRecogida);
    await falla(TextosApp.devolucion, _dia10(11), _dia10(13), TextosApp.errorDevolucion);
  });

  testWidgets('cambiar la recogida descarta el espacio elegido', (tester) async {
    await _abrir(tester, _CatalogoFalso());
    await _llenar(tester);
    await _tocarCampo(tester, TextosApp.espacio);
    await _tocar(tester, 'Sala 01');

    await _fecha(tester, TextosApp.recogida, _dia10(8));

    expect(find.text('Sala 01'), findsNothing);
    expect(_continuarHabilitado(tester), isFalse);
  });

  testWidgets('si no hay espacios disponibles, lo avisa', (tester) async {
    await _abrir(tester, _CatalogoFalso()..alPedir = () async => const []);
    await _llenar(tester);

    await _tocarCampo(tester, TextosApp.espacio);

    expect(find.text(TextosApp.sinEspacios), findsOneWidget);
  });

  testWidgets('si falla la consulta de espacios, "Reintentar" vuelve a pedirlos', (tester) async {
    final catalogo = _CatalogoFalso();
    final bien = catalogo.alPedir;
    catalogo.alPedir = () async => throw Exception('sin red');
    await _abrir(tester, catalogo);
    await _llenar(tester);
    await _tocarCampo(tester, TextosApp.espacio);
    expect(find.text(TextosApp.errorConexion), findsOneWidget);

    catalogo.alPedir = bien;
    await _tocar(tester, TextosApp.reintentar);

    expect(find.text('Sala 01'), findsOneWidget);
  });

  testWidgets('si la sesión ya no se puede renovar, va al inicio de sesión', (tester) async {
    const marcaLogin = Key('inicio-de-sesion');
    final catalogo = _CatalogoFalso()..alPedir = () async => throw const SesionVencida();
    tester.view.physicalSize = const Size(600, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final enrutador = GoRouter(initialLocation: Rutas.nuevoEvento, routes: [
      GoRoute(path: Rutas.nuevoEvento, builder: (_, _) => _pagina(catalogo)),
      GoRoute(path: Rutas.inicio, builder: (_, _) => const Scaffold(key: marcaLogin)),
    ]);
    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
    await _llenar(tester);

    await _tocarCampo(tester, TextosApp.espacio);

    expect(find.byKey(marcaLogin), findsOneWidget);
  });

  testWidgets('la fecha y la hora se eligen con los selectores del sistema', (tester) async {
    await _abrir(tester, _CatalogoFalso(), selectorReal: true);

    await _tocarCampo(tester, TextosApp.inicioEvento);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await _tocar(tester, 'OK');
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await _tocar(tester, 'OK');

    // Se aceptó "hoy a esta hora": la fecha queda puesta en el campo.
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(find.textContaining(' · '), findsOneWidget);
  });
}
