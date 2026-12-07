import 'dart:async';
import 'dart:math';

import 'package:app/datos/modelos/area_asignada.dart';
import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/nueva_solicitud.dart';
import 'package:app/datos/modelos/recurso.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/nuevo_evento/nuevo_evento_vm.dart';
import 'package:app/funcionalidades/nuevo_evento/solicitud_vm.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/pagina_catalogo.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/pagina_resumen.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/tarjeta_recurso.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _SinEspacios implements RepositorioCatalogo {
  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async => const [];
}

class _Recursos implements RepositorioRecursos {
  Future<List<Recurso>> Function() alPedir = () async => const [_silla, _camara];

  @override
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion) => alPedir();
}

class _Registro implements RepositorioNuevaSolicitud {
  Future<void> Function() responder = () async {};

  @override
  Future<void> registrar(NuevaSolicitud solicitud, {required String clave}) => responder();

  Object? errorReparto;

  /// Cuántas unidades como máximo se cubren de cada recurso.
  int? tope;

  @override
  Future<List<List<AreaAsignada>>> reparto(NuevaSolicitud solicitud) async {
    if (errorReparto != null) throw errorReparto!;
    return [
      for (final eleccion in solicitud.elegidos)
        [AreaAsignada(nombre: 'Logística', cantidad: min(eleccion.cantidad, tope ?? eleccion.cantidad))],
    ];
  }
}

const _silla =
    Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 2, tipo: TipoRecurso.material);
const _camara = Recurso(
  id: 5,
  nombre: 'Cámara',
  categoriaId: 7,
  porCantidad: false,
  libres: 1,
  numeroInventario: 'INV-5',
  caracteristicas: 'Sensor de 24 MP',
);

/// Para los filtros: dos áreas y dos categorías.
const _variado = [
  Recurso(
    id: 4,
    nombre: 'Silla',
    categoriaId: 9,
    categoria: 'Mobiliario',
    tipo: TipoRecurso.material,
    porCantidad: true,
    libres: 10,
    areas: [AreaRecurso(id: 1, nombre: 'Logística', libres: 10)],
  ),
  Recurso(
    id: 5,
    nombre: 'Cámara',
    categoriaId: 7,
    categoria: 'Audiovisual',
    porCantidad: false,
    libres: 1,
    areas: [AreaRecurso(id: 2, nombre: 'Sistemas', libres: 1)],
  ),
];

const _marcaLogin = Key('inicio-de-sesion');

/// El catálogo abierto desde una pantalla anterior, que anota con qué se regresa.
Future<List<bool?>> _abrir(WidgetTester tester, _Recursos recursos, [_Registro? registro]) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final evento = NuevoEventoVm(_SinEspacios())
    ..cambiarNombre('Encuentro')
    ..cambiarObjetivo('Compartir proyectos')
    ..cambiarJustificacion('Fin de semestre')
    ..cambiarInicio(DateTime(2026, 12, 10, 10))
    ..cambiarFin(DateTime(2026, 12, 10, 12))
    ..cambiarRecogida(DateTime(2026, 12, 10, 9))
    ..cambiarDevolucion(DateTime(2026, 12, 10, 13))
    ..elegirEspacio(const Espacio(id: 1, nombre: 'Sala 01'));
  final vm = SolicitudVm(evento, recursos, registro ?? _Registro());
  final regresos = <bool?>[];
  Widget conVm(Widget pagina) => ChangeNotifierProvider<SolicitudVm>.value(value: vm, child: pagina);
  final enrutador = GoRouter(routes: [
    GoRoute(
      path: Rutas.inicio,
      builder: (context, _) => Scaffold(
        key: _marcaLogin,
        body: TextButton(
          onPressed: () async => regresos.add(await context.push<bool>(Rutas.catalogo)),
          child: const Text('abrir'),
        ),
      ),
    ),
    GoRoute(path: Rutas.catalogo, builder: (_, _) => conVm(const PaginaCatalogo())),
    GoRoute(path: Rutas.resumen, builder: (_, _) => conVm(const PaginaResumen())),
  ]);
  await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
  await _tocar(tester, find.text('abrir'));
  return regresos;
}

Future<void> _tocar(WidgetTester tester, Finder donde) async {
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra una tarjeta por recurso: por cantidad con sus libres, por unidad con inventario y casilla',
      (tester) async {
    await _abrir(tester, _Recursos());

    expect(find.text(TextosApp.disponibles(2)), findsOneWidget);
    expect(find.text(TextosApp.numeroInventario('INV-5')), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);

    // El "+" no pasa de las libres.
    final mas = find.byTooltip(TextosApp.pedirUnaMas);
    await _tocar(tester, mas);
    await _tocar(tester, mas);
    expect(find.text('2'), findsOneWidget);
    final boton = find.ancestor(of: mas, matching: find.byType(IconButton)).first;
    expect(tester.widget<IconButton>(boton).onPressed, isNull);
  });

  testWidgets('separa lo disponible de lo que se pide por prioridad y el "+" llega a la suma (RF-92)', (tester) async {
    await _abrir(
      tester,
      _Recursos()
        ..alPedir = () async => const [
              Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 1, porPrioridad: 2),
              Recurso(id: 5, nombre: 'Cámara', categoriaId: 7, porCantidad: false, libres: 0, porPrioridad: 1),
            ],
    );

    expect(find.text(TextosApp.disponibles(1)), findsOneWidget);
    expect(find.text(TextosApp.porPrioridad(2)), findsOneWidget);
    // La unidad suelta no está libre: solo lleva la marca.
    expect(find.text(TextosApp.porPrioridadEtiqueta), findsOneWidget);

    final mas = find.byTooltip(TextosApp.pedirUnaMas);
    for (var toques = 0; toques < 3; toques++) {
      await _tocar(tester, mas);
    }
    await _tocar(tester, find.byType(Checkbox));

    expect(find.text('3'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(find.text(TextosApp.pidesYHay(3, 1)), findsNothing);
  });

  testWidgets('al tocar una tarjeta se ven completas sus características', (tester) async {
    await _abrir(tester, _Recursos());
    int? lineas() => tester.widget<Text>(find.text('Sensor de 24 MP')).maxLines;

    expect(lineas(), 2);
    await _tocar(tester, find.text('Cámara'));
    expect(lineas(), isNull);
  });

  testWidgets('"Continuar" abre el resumen y al regresar no se pierde lo elegido', (tester) async {
    await _abrir(tester, _Recursos());
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));
    await _tocar(tester, find.byType(Checkbox));

    await _tocar(tester, find.text(TextosApp.continuar));

    for (final dato in ['Encuentro', 'Compartir proyectos', 'Fin de semestre', 'Sala 01', 'Silla', 'Cámara']) {
      expect(find.text(dato), findsOneWidget, reason: dato);
    }
    // La silla y la cámara, una de cada una.
    expect(find.text(TextosApp.cantidadUnidades(1)), findsNWidgets(2));
    expect(find.text(TextosApp.numeroInventario('INV-5')), findsOneWidget);

    await _tocar(tester, find.byTooltip(TextosApp.volver));

    expect(find.text('1'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('se puede continuar solo con el espacio', (tester) async {
    await _abrir(tester, _Recursos()..alPedir = () async => const []);
    expect(find.text(TextosApp.sinRecursos), findsOneWidget);

    await _tocar(tester, find.text(TextosApp.continuar));

    expect(find.text(TextosApp.soloEspacio), findsOneWidget);
  });

  testWidgets('al confirmar se bloquea el botón y después regresa avisando que se envió', (tester) async {
    final respuesta = Completer<void>();
    final regresos = await _abrir(tester, _Recursos(), _Registro()..responder = () => respuesta.future);
    await _tocar(tester, find.text(TextosApp.continuar));

    await tester.tap(find.text(TextosApp.confirmarSolicitud));
    await tester.pump();
    expect(tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed, isNull);
    respuesta.complete();
    await tester.pumpAndSettle();

    // El resumen y el catálogo se cierran.
    expect(regresos, [true]);
  });

  testWidgets('si el servidor rechaza, muestra su aviso y se queda en el resumen', (tester) async {
    final registro = _Registro()..responder = () async => throw const SolicitudRechazada('No hay unidades suficientes.');
    final regresos = await _abrir(tester, _Recursos(), registro);
    await _tocar(tester, find.text(TextosApp.continuar));

    await _tocar(tester, find.text(TextosApp.confirmarSolicitud));

    expect(find.text('No hay unidades suficientes.'), findsOneWidget);
    expect(find.text('Encuentro'), findsOneWidget);
    expect(regresos, isEmpty);
  });

  testWidgets('si falla el catálogo no deja continuar y "Reintentar" lo vuelve a pedir', (tester) async {
    final recursos = _Recursos();
    final bien = recursos.alPedir;
    recursos.alPedir = () async => throw Exception('sin red');
    await _abrir(tester, recursos);

    expect(find.text(TextosApp.errorConexion), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.continuar)).onPressed, isNull);

    recursos.alPedir = bien;
    await _tocar(tester, find.text(TextosApp.reintentar));
    expect(find.text('Cámara'), findsOneWidget);
  });

  testWidgets('con la sesión vencida va al inicio de sesión', (tester) async {
    await _abrir(tester, _Recursos()..alPedir = () async => throw const SesionVencida());

    expect(find.byKey(_marcaLogin), findsOneWidget);
    expect(find.text(TextosApp.catalogoRecursos), findsNothing);
  });

  Finder buscador() => find.widgetWithText(TextFormField, TextosApp.buscarRecursos);

  /// Los nombres de los recursos que tienen tarjeta.
  List<String> enPantalla(WidgetTester tester) =>
      [for (final tarjeta in tester.widgetList<TarjetaRecurso>(find.byType(TarjetaRecurso))) tarjeta.recurso.nombre];

  Future<void> abrirVariado(WidgetTester tester) => _abrir(tester, _Recursos()..alPedir = () async => _variado);

  testWidgets('mientras se escribe en el buscador quedan solo los que coinciden, o se avisa que ninguno',
      (tester) async {
    await abrirVariado(tester);

    await tester.enterText(buscador(), 'cama');
    await tester.pumpAndSettle();
    expect(enPantalla(tester), ['Cámara']);

    await tester.enterText(buscador(), 'proyector');
    await tester.pumpAndSettle();
    expect(enPantalla(tester), isEmpty);
    expect(find.text(TextosApp.sinResultados), findsOneWidget);
  });

  testWidgets('"Todos", "Equipos" y "Material" filtran sin perder lo elegido', (tester) async {
    await abrirVariado(tester);
    bool activo(String texto) => tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, texto)).selected;
    expect(activo(TextosApp.filtroTodos), isTrue);
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));

    await _tocar(tester, find.text(TextosApp.filtroEquipos));
    expect(enPantalla(tester), ['Cámara']);
    expect((activo(TextosApp.filtroTodos), activo(TextosApp.filtroEquipos)), (false, true));
    await _tocar(tester, find.text(TextosApp.filtroMaterial));
    expect(enPantalla(tester), ['Silla']);
    await _tocar(tester, find.text(TextosApp.filtroTodos));

    expect(enPantalla(tester), ['Silla', 'Cámara']);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('el panel filtra por área y categoría, el botón se marca y "Limpiar filtros" lo quita', (tester) async {
    await abrirVariado(tester);
    bool marcado() => tester.widget<Badge>(find.byType(Badge)).isLabelVisible;
    expect(marcado(), isFalse);
    expect(find.text(TextosApp.limpiarFiltros), findsNothing);

    await _tocar(tester, find.byTooltip(TextosApp.filtros));
    await _tocar(tester, find.text(TextosApp.todasLasAreas));
    await _tocar(tester, find.text('Sistemas').last);
    await _tocar(tester, find.text(TextosApp.todasLasCategorias));
    await _tocar(tester, find.text('Audiovisual').last);
    await _tocar(tester, find.text(TextosApp.aceptar));

    expect(enPantalla(tester), ['Cámara']);
    expect(marcado(), isTrue);

    await _tocar(tester, find.text(TextosApp.limpiarFiltros));
    expect(enPantalla(tester), ['Silla', 'Cámara']);
    expect(marcado(), isFalse);
  });

  testWidgets('al salir del catálogo y volver se conservan la búsqueda y lo elegido', (tester) async {
    await abrirVariado(tester);
    await tester.enterText(buscador(), 'silla');
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));

    await _tocar(tester, find.byTooltip(TextosApp.volver));
    await _tocar(tester, find.text('abrir'));

    expect(find.descendant(of: buscador(), matching: find.text('silla')), findsOneWidget);
    expect(enPantalla(tester), ['Silla']);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('si el reparto no alcanza, al volver se consulta otra vez la disponibilidad', (tester) async {
    final recursos = _Recursos();
    var consultas = 0;
    recursos.alPedir = () async {
      consultas++;
      return const [_silla];
    };
    await _abrir(tester, recursos, _Registro()..errorReparto = const SolicitudRechazada('No hay unidades.'));
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));
    await _tocar(tester, find.text(TextosApp.continuar));

    await _tocar(tester, find.byTooltip(TextosApp.volver));

    expect(consultas, 2);
  });

  testWidgets('si quedan menos de las elegidas, la tarjeta lo avisa y no deja subir (RF-67)', (tester) async {
    final recursos = _Recursos();
    await _abrir(tester, recursos);
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));
    await _tocar(tester, find.byType(Checkbox));
    expect(find.text(TextosApp.pidesYHay(2, 2)), findsNothing);

    // Alguien apartó una silla y la cámara; al volver al catálogo se consulta de nuevo.
    recursos.alPedir = () async =>
        const [Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 1)];
    await _tocar(tester, find.byTooltip(TextosApp.volver));
    await _tocar(tester, find.text('abrir'));

    expect(find.text(TextosApp.pidesYHay(2, 1)), findsOneWidget);
    expect(find.text(TextosApp.pidesYHay(1, 0)), findsOneWidget);
    final mas = find.ancestor(of: find.byTooltip(TextosApp.pedirUnaMas), matching: find.byType(IconButton)).first;
    expect(tester.widget<IconButton>(mas).onPressed, isNull);

    // Quitada la cámara, ya no se puede volver a marcar.
    await _tocar(tester, find.byType(Checkbox));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
  });

  testWidgets('al volver de un resumen con faltante se consulta otra vez la disponibilidad', (tester) async {
    final recursos = _Recursos();
    var consultas = 0;
    recursos.alPedir = () async {
      consultas++;
      return const [_silla];
    };
    await _abrir(tester, recursos, _Registro()..tope = 0);
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));
    await _tocar(tester, find.text(TextosApp.continuar));

    await _tocar(tester, find.byTooltip(TextosApp.volver));

    expect(consultas, 2);
  });

  testWidgets('al confirmar la cancelación se cierran el resumen y el catálogo sin enviar', (tester) async {
    var envios = 0;
    final regresos = await _abrir(
      tester,
      _Recursos(),
      _Registro()
        ..tope = 0
        ..responder = () async => envios++,
    );
    await _tocar(tester, find.byTooltip(TextosApp.pedirUnaMas));
    await _tocar(tester, find.text(TextosApp.continuar));

    await _tocar(tester, find.text(TextosApp.cancelarSolicitud));
    await _tocar(tester, find.widgetWithText(TextButton, TextosApp.cancelarSolicitud).last);

    expect(regresos, [false]);
    expect(envios, 0);
  });
}
