import 'dart:async';

import 'package:app/datos/modelos/area_asignada.dart';
import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/espacio_no_disponible.dart';
import 'package:app/datos/modelos/nueva_solicitud.dart';
import 'package:app/datos/modelos/recurso.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/nuevo_evento/nuevo_evento_vm.dart';
import 'package:app/funcionalidades/nuevo_evento/solicitud_vm.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/pagina_resumen.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _Espacios implements RepositorioCatalogo {
  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async =>
      const [Espacio(id: 2, nombre: 'Sala 02')];
}

class _Recursos implements RepositorioRecursos {
  _Recursos([this.lista = const [_silla, _camara]]);

  final List<Recurso> lista;

  @override
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion) async => lista;
}

class _Registro implements RepositorioNuevaSolicitud {
  Future<List<List<AreaAsignada>>> Function() repartir = () async => const [
        [AreaAsignada(nombre: 'Logística', cantidad: 3), AreaAsignada(nombre: 'Sistemas', cantidad: 1)],
        [AreaAsignada(nombre: 'Audiovisual', cantidad: 1)],
      ];

  @override
  Future<List<List<AreaAsignada>>> reparto(NuevaSolicitud solicitud) => repartir();

  final enviadas = <NuevaSolicitud>[];
  Object? errorEnvio;

  @override
  Future<void> registrar(NuevaSolicitud solicitud, {required String clave}) async {
    enviadas.add(solicitud);
    if (errorEnvio != null) throw errorEnvio!;
  }
}

const _silla = Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 10);
const _camara =
    Recurso(id: 5, nombre: 'Cámara', categoriaId: 7, porCantidad: false, libres: 1, numeroInventario: 'INV-5');

const _marcaLogin = Key('inicio-de-sesion');

/// El resumen de 4 sillas y 1 cámara (o solo del espacio).
Future<void> _abrir(WidgetTester tester, _Registro registro, {bool conRecursos = true, Recurso silla = _silla}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final evento = NuevoEventoVm(_Espacios())
    ..cambiarNombre('Encuentro')
    ..cambiarObjetivo('Compartir proyectos')
    ..cambiarJustificacion('Fin de semestre')
    ..cambiarInicio(DateTime(2026, 12, 10, 10))
    ..cambiarFin(DateTime(2026, 12, 10, 12))
    ..cambiarRecogida(DateTime(2026, 12, 10, 9))
    ..cambiarDevolucion(DateTime(2026, 12, 10, 13))
    ..elegirEspacio(const Espacio(id: 1, nombre: 'Sala 01'));
  final vm = SolicitudVm(evento, _Recursos([silla, _camara]), registro);
  await vm.cargar();
  if (conRecursos) {
    vm
      ..cambiarCantidad(silla, 4)
      ..cambiarCantidad(_camara, 1);
  }
  final enrutador = GoRouter(initialLocation: Rutas.resumen, routes: [
    GoRoute(path: Rutas.inicio, builder: (_, _) => const Scaffold(key: _marcaLogin)),
    GoRoute(
      path: Rutas.resumen,
      builder: (_, _) => ChangeNotifierProvider<SolicitudVm>.value(value: vm, child: const PaginaResumen()),
    ),
  ]);
  await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
  // Sin pumpAndSettle: el indicador de espera no deja de girar.
  await tester.pump();
  await tester.pump();
}

bool _sePuedeConfirmar(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, TextosApp.confirmarSolicitud)).onPressed != null;

void main() {
  testWidgets('cada recurso dice su área y, si son varias, cuántas unidades pone cada una (RF-39)', (tester) async {
    await _abrir(tester, _Registro());

    Finder bajo(String recurso, String texto) =>
        find.descendant(of: find.widgetWithText(ListTile, recurso), matching: find.text(texto));
    expect(bajo('Silla', TextosApp.procedencia('Logística', 3)), findsOneWidget);
    expect(bajo('Silla', TextosApp.procedencia('Sistemas', 1)), findsOneWidget);
    // De una sola área no hace falta repetir la cantidad.
    expect(bajo('Cámara', TextosApp.procedencia('Audiovisual')), findsOneWidget);
    expect(bajo('Cámara', TextosApp.numeroInventario('INV-5')), findsOneWidget);
    expect(find.text(TextosApp.repartoPuedeCambiar), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isTrue);
  });

  testWidgets('mientras no llega el reparto no deja confirmar', (tester) async {
    final respuesta = Completer<List<List<AreaAsignada>>>();
    await _abrir(tester, _Registro()..repartir = () => respuesta.future);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isFalse);

    respuesta.complete(const [
      [AreaAsignada(nombre: 'Logística', cantidad: 4)],
      [AreaAsignada(nombre: 'Audiovisual', cantidad: 1)],
    ]);
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.procedencia('Logística')), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isTrue);
  });

  testWidgets('si el reparto falla ofrece Reintentar', (tester) async {
    final registro = _Registro();
    final bien = registro.repartir;
    registro.repartir = () async => throw Exception('sin red');
    await _abrir(tester, registro);

    expect(find.text(TextosApp.errorConexion), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isFalse);

    registro.repartir = bien;
    await tester.tap(find.text(TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.errorConexion), findsNothing);
    expect(find.text(TextosApp.procedencia('Audiovisual')), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isTrue);
  });

  testWidgets('si no alcanza se ve el aviso del servidor', (tester) async {
    await _abrir(tester, _Registro()..repartir = () async => throw const SolicitudRechazada('No hay unidades.'));

    expect(find.text('No hay unidades.'), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isFalse);
  });

  testWidgets('solo con el espacio se confirma sin hablar del reparto', (tester) async {
    await _abrir(tester, _Registro()..repartir = () async => const [], conRecursos: false);

    expect(find.text(TextosApp.repartoPuedeCambiar), findsNothing);
    expect(_sePuedeConfirmar(tester), isTrue);
  });

  testWidgets('con la sesión vencida regresa al inicio de sesión', (tester) async {
    await _abrir(tester, _Registro()..repartir = () async => throw const SesionVencida());
    await tester.pumpAndSettle();

    expect(find.byKey(_marcaLogin), findsOneWidget);
  });

  /// Pidió 4 sillas y solo quedan 3.
  _Registro conFaltante() => _Registro()
    ..repartir = () async => const [
          [AreaAsignada(nombre: 'Logística', cantidad: 3)],
          [AreaAsignada(nombre: 'Audiovisual', cantidad: 1)],
        ];

  testWidgets('con faltante dice lo cubierto y solo deja continuar con lo disponible o cancelar (RF-67)',
      (tester) async {
    await _abrir(tester, conFaltante());

    expect(find.text(TextosApp.cubierto('Silla', 3, 4)), findsOneWidget);
    expect(find.text(TextosApp.cubierto('Cámara', 1, 1)), findsNothing);
    expect(find.text(TextosApp.confirmarSolicitud), findsNothing);
    expect(find.text(TextosApp.continuarConDisponible), findsOneWidget);
    expect(find.text(TextosApp.cancelarSolicitud), findsOneWidget);
  });

  testWidgets('"Cancelar solicitud" pide confirmación y "Volver" no cambia nada', (tester) async {
    final registro = conFaltante();
    await _abrir(tester, registro);

    await tester.tap(find.text(TextosApp.cancelarSolicitud));
    await tester.pumpAndSettle();
    expect(find.text(TextosApp.confirmarCancelacion), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, TextosApp.volver));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.confirmarCancelacion), findsNothing);
    expect(find.text(TextosApp.continuarConDisponible), findsOneWidget);
    expect(registro.enviadas, isEmpty);
  });

  testWidgets('sin el espacio avisa, no deja confirmar y permite elegir otro conservando lo demás', (tester) async {
    final registro = _Registro();
    final bien = registro.repartir;
    registro.repartir = () async => throw const EspacioNoDisponible();
    await _abrir(tester, registro);

    expect(find.text(TextosApp.espacioNoDisponible), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isFalse);

    registro.repartir = bien;
    await tester.tap(find.text(TextosApp.elegirOtroEspacio));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sala 02'));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.espacioNoDisponible), findsNothing);
    expect(find.text('Sala 02'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Silla'), findsOneWidget);
    expect(_sePuedeConfirmar(tester), isTrue);
  });

  /// Pide 4 sillas: 3 libres y la otra la tiene alguien de nivel inferior.
  const porPrioridad =
      Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 3, porPrioridad: 2);

  testWidgets('por prioridad pide confirmación antes de enviar y "Volver" no envía nada', (tester) async {
    final registro = _Registro();
    await _abrir(tester, registro, silla: porPrioridad);

    await tester.tap(find.text(TextosApp.confirmarSolicitud));
    await tester.pumpAndSettle();
    expect(find.text(TextosApp.avisoPrioridad), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, TextosApp.volver));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.avisoPrioridad), findsNothing);
    expect(registro.enviadas, isEmpty);
  });

  testWidgets('al aceptar el aviso de prioridad se envía', (tester) async {
    // Con error el resumen no intenta cerrarse: aquí no tiene pantalla anterior.
    final registro = _Registro()..errorEnvio = Exception('sin red');
    await _abrir(tester, registro, silla: porPrioridad);

    await tester.tap(find.text(TextosApp.confirmarSolicitud));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, TextosApp.confirmarSolicitud));
    await tester.pumpAndSettle();

    expect(registro.enviadas.single.toJson()['renglones'], contains(containsPair('por_prioridad', true)));
  });
}
