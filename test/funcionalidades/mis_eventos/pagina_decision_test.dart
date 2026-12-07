import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/detalle_evento_vm.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_detalle_evento.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _motivo = 'El equipo entra a mantenimiento';

class _Servidor implements RepositorioDetalleEvento, RepositorioCancelaciones, RepositorioDecisiones {
  final continuados = <List<int>>[];
  final cancelaciones = <({int ocupacionId, int cantidad})?>[];
  List<CambioPorDecidir> porDecidir = const [CambioPorDecidir(id: 31, motivo: _motivo)];
  EstadoEvento estado = EstadoEvento.confirmado;
  Future<void> Function() responder = () async {};

  @override
  Future<DetalleEvento> detalle(int id) async => DetalleEvento(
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
              ocupacionId: 8,
              nombre: 'Auditorio',
              esEspacio: true,
              unidades: 1,
              estado: EstadoUnidades.reservado,
              entregadas: 0,
            ),
          ]),
        ],
        plazoCancelacion: PlazoCancelacion(tardiaDesde: DateTime(2026, 11, 25, 9), registraFalta: true),
        porDecidir: porDecidir,
      );

  @override
  Future<void> continuar(int id, {required List<int> cambios, required String clave}) async {
    continuados.add(cambios);
    await responder();
    porDecidir = const [];
  }

  @override
  Future<void> cancelar(
    int id, {
    required String motivo,
    ({int ocupacionId, int cantidad})? unidades,
    required String clave,
  }) async {
    cancelaciones.add(unidades);
    estado = EstadoEvento.cancelado;
    porDecidir = const [];
  }
}

Future<void> _abrir(WidgetTester tester, _Servidor servidor, {DateTime? ahora}) async {
  tester.view.physicalSize = const Size(600, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: TemaApp.claro,
    home: ChangeNotifierProvider(
      create: (_) => DetalleEventoVm(
        servidor,
        12,
        cancelaciones: servidor,
        decisiones: servidor,
        reloj: () => ahora ?? DateTime(2026, 11, 20),
      ),
      child: const PaginaDetalleEvento(),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra el motivo y deja elegir entre continuar o cancelar (RF-47)', (tester) async {
    await _abrir(tester, _Servidor());

    expect(find.text(TextosApp.teQuitaronUnidades), findsOneWidget);
    expect(find.text(TextosApp.motivoDelCambio(_motivo)), findsOneWidget);
    expect(find.text(TextosApp.sinRespuestaSeMantiene), findsOneWidget);
    expect(find.text(TextosApp.continuarConLoDemas), findsOneWidget);
    expect(find.text(TextosApp.cancelarEvento), findsOneWidget);
  });

  testWidgets('sin nada que decidir no pregunta', (tester) async {
    await _abrir(tester, _Servidor()..porDecidir = const []);

    expect(find.text(TextosApp.teQuitaronUnidades), findsNothing);
    expect(find.text(TextosApp.continuarConLoDemas), findsNothing);
  });

  testWidgets('al continuar deja de preguntar y el evento sigue igual', (tester) async {
    final servidor = _Servidor();
    await _abrir(tester, servidor);

    await _tocar(tester, TextosApp.continuarConLoDemas);

    expect(servidor.continuados.single, [31]);
    expect(servidor.cancelaciones, isEmpty);
    expect(find.text(TextosApp.teQuitaronUnidades), findsNothing);
    expect(find.text('Auditorio'), findsOneWidget);
    expect(find.text(TextosApp.cancelarEvento), findsOneWidget);
  });

  testWidgets('cancelar desde el aviso pide el motivo y libera todo', (tester) async {
    final servidor = _Servidor();
    await _abrir(tester, servidor);
    await _tocar(tester, TextosApp.cancelarEvento);

    await tester.enterText(find.byType(TextField), 'Ya no me alcanza');
    await tester.pumpAndSettle();
    await _tocar(tester, TextosApp.botonConfirmarCancelacion);

    expect(servidor.cancelaciones, [null]);
    expect(find.text(TextosApp.teQuitaronUnidades), findsNothing);
    expect(find.text('CANCELADO'), findsOneWidget);
  });

  testWidgets('pasada la hora de recogida solo queda continuar', (tester) async {
    await _abrir(tester, _Servidor(), ahora: DateTime(2026, 11, 26, 9));

    expect(find.text(TextosApp.continuarConLoDemas), findsOneWidget);
    expect(find.text(TextosApp.cancelarEvento), findsNothing);
  });

  testWidgets('si el servidor rechaza continuar muestra su aviso', (tester) async {
    final servidor = _Servidor()
      ..responder = () async => throw const SolicitudRechazada('Ya no hay nada por decidir en este evento.');
    await _abrir(tester, servidor);

    await _tocar(tester, TextosApp.continuarConLoDemas);

    expect(find.text('Ya no hay nada por decidir en este evento.'), findsOneWidget);
  });
}
