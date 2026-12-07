import 'dart:async';

import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/detalle_evento_vm.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_detalle_evento.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

typedef _Envio = ({String motivo, ({int ocupacionId, int cantidad})? unidades});

class _Servidor implements RepositorioDetalleEvento, RepositorioCancelaciones {
  final envios = <_Envio>[];
  int consultas = 0;
  DateTime tardiaDesde = DateTime(2026, 11, 25, 9);
  EstadoEvento estado = EstadoEvento.confirmado;
  Future<void> Function() responder = () async {};

  @override
  Future<DetalleEvento> detalle(int id) async {
    consultas++;
    return DetalleEvento(
      evento: Evento(
        id: id,
        nombre: 'Encuentro',
        lugar: 'Sala 01',
        inicio: DateTime(2026, 11, 26, 10),
        fin: DateTime(2026, 11, 26, 14),
        devolucion: DateTime(2026, 11, 26, 15),
        estado: estado,
      ),
      objetivo: 'Compartir proyectos',
      recogida: DateTime(2026, 11, 26, 9),
      partes: const [
        ParteEvento(area: 'Audiovisuales', estado: EstadoEvento.confirmado, articulos: [
          ArticuloEvento(
            ocupacionId: 7,
            nombre: 'Proyector',
            esEspacio: false,
            unidades: 3,
            estado: EstadoUnidades.reservado,
            entregadas: 0,
          ),
          ArticuloEvento(
            ocupacionId: 8,
            nombre: 'Auditorio',
            esEspacio: true,
            unidades: 1,
            estado: EstadoUnidades.reservado,
            entregadas: 0,
          ),
        ]),
      ],
      plazoCancelacion: PlazoCancelacion(tardiaDesde: tardiaDesde, registraFalta: true),
    );
  }

  @override
  Future<void> cancelar(
    int id, {
    required String motivo,
    ({int ocupacionId, int cantidad})? unidades,
    required String clave,
  }) async {
    envios.add((motivo: motivo, unidades: unidades));
    await responder();
    if (unidades == null) estado = EstadoEvento.cancelado;
  }
}

Widget _conVm(_Servidor servidor, DateTime? ahora) => ChangeNotifierProvider(
      create: (_) =>
          DetalleEventoVm(servidor, 12, cancelaciones: servidor, reloj: () => ahora ?? DateTime(2026, 11, 20)),
      child: const PaginaDetalleEvento(),
    );

void _superficieAlta(WidgetTester tester) {
  tester.view.physicalSize = const Size(600, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _abrir(WidgetTester tester, _Servidor servidor, {DateTime? ahora}) async {
  _superficieAlta(tester);
  await tester.pumpWidget(MaterialApp(theme: TemaApp.claro, home: _conVm(servidor, ahora)));
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

final _confirmar = find.widgetWithText(OutlinedButton, TextosApp.botonConfirmarCancelacion);

bool _activo(WidgetTester tester) => tester.widget<OutlinedButton>(_confirmar).onPressed != null;

void main() {
  testWidgets('ofrece cancelar el evento y cada artículo, nunca el espacio por separado', (tester) async {
    final servidor = _Servidor();
    await _abrir(tester, servidor);

    expect(find.text(TextosApp.cancelarEvento), findsOneWidget);
    expect(find.text(TextosApp.cancelarArticulo), findsOneWidget);

    await _tocar(tester, TextosApp.cancelarEvento);
    await _tocar(tester, TextosApp.volver);

    expect(servidor.envios, isEmpty);
    expect(servidor.consultas, 1);
  });

  testWidgets('pasada la hora de recogida no ofrece cancelar', (tester) async {
    await _abrir(tester, _Servidor(), ahora: DateTime(2026, 11, 26, 9));

    expect(find.text(TextosApp.cancelarEvento), findsNothing);
    expect(find.text(TextosApp.cancelarArticulo), findsNothing);
  });

  testWidgets('cancela el evento con motivo obligatorio y actualiza el detalle', (tester) async {
    final servidor = _Servidor();
    await _abrir(tester, servidor);
    await _tocar(tester, TextosApp.cancelarEvento);

    expect(_activo(tester), isFalse);
    expect(find.text(TextosApp.avisoFalta), findsNothing);

    await tester.enterText(find.byType(TextField), 'Se suspendió');
    await tester.pumpAndSettle();
    await tester.tap(_confirmar);
    await tester.pumpAndSettle();

    expect(servidor.envios.single, (motivo: 'Se suspendió', unidades: null));
    expect(_confirmar, findsNothing);
    expect(find.text(TextosApp.eventoCancelado), findsOneWidget);
    expect(find.text('CANCELADO'), findsOneWidget);
    expect(find.text(TextosApp.cancelarEvento), findsNothing);
  });

  testWidgets('cancela las unidades elegidas de un artículo', (tester) async {
    final servidor = _Servidor();
    await _abrir(tester, servidor);
    await _tocar(tester, TextosApp.cancelarArticulo);

    await tester.enterText(find.byType(TextField), 'Sobran');
    await tester.tap(find.byTooltip(TextosApp.cancelarUnaMas));
    await tester.pumpAndSettle();
    await tester.tap(_confirmar);
    await tester.pumpAndSettle();

    expect(servidor.envios.single, (motivo: 'Sobran', unidades: (ocupacionId: 7, cantidad: 2)));
    expect(find.text(TextosApp.unidadesCanceladas), findsOneWidget);
    expect(servidor.consultas, 2);
  });

  testWidgets('pasado el límite advierte que quedará una falta', (tester) async {
    await _abrir(tester, _Servidor()..tardiaDesde = DateTime(2026, 11, 19));

    await _tocar(tester, TextosApp.cancelarEvento);

    expect(find.text(TextosApp.avisoFalta), findsOneWidget);
  });

  testWidgets('si el servidor la rechaza muestra su aviso y conserva el motivo', (tester) async {
    final servidor = _Servidor()..responder = () async => throw const SolicitudRechazada('La recogida ya comenzó.');
    await _abrir(tester, servidor);
    await _tocar(tester, TextosApp.cancelarEvento);
    await tester.enterText(find.byType(TextField), 'Se suspendió');
    await tester.pumpAndSettle();

    await tester.tap(_confirmar);
    await tester.pumpAndSettle();

    expect(find.text('La recogida ya comenzó.'), findsOneWidget);
    expect(find.text('Se suspendió'), findsOneWidget);

    await _tocar(tester, TextosApp.volver);
    expect(servidor.consultas, 2);
  });

  testWidgets('mientras envía no se puede salir ni confirmar otra vez', (tester) async {
    final respuesta = Completer<void>();
    final servidor = _Servidor()..responder = () => respuesta.future;
    await _abrir(tester, servidor);
    await _tocar(tester, TextosApp.cancelarEvento);
    await tester.enterText(find.byType(TextField), 'Se suspendió');
    await tester.pump();

    await tester.tap(_confirmar);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, TextosApp.volver)).onPressed, isNull);

    respuesta.complete();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('si la sesión ya no se puede renovar al enviar, va al inicio de sesión', (tester) async {
    const marcaLogin = Key('inicio-de-sesion');
    final servidor = _Servidor()..responder = () async => throw const SesionVencida();
    final enrutador = GoRouter(initialLocation: Rutas.detalleDe(12), routes: [
      GoRoute(path: Rutas.detalleEvento, builder: (context, state) => _conVm(servidor, null)),
      GoRoute(path: Rutas.inicio, builder: (context, state) => const Scaffold(key: marcaLogin)),
    ]);
    _superficieAlta(tester);
    await tester.pumpWidget(MaterialApp.router(theme: TemaApp.claro, routerConfig: enrutador));
    await tester.pumpAndSettle();
    await _tocar(tester, TextosApp.cancelarEvento);
    await tester.enterText(find.byType(TextField), 'Se suspendió');
    await tester.pumpAndSettle();

    await tester.tap(_confirmar);
    await tester.pumpAndSettle();

    expect(find.byKey(marcaLogin), findsOneWidget);
  });
}
