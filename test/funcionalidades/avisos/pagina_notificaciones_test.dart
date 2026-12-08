import 'package:app/datos/modelos/aviso.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/repositorios/repositorio_avisos.dart';
import 'package:app/funcionalidades/avisos/avisos_vm.dart';
import 'package:app/funcionalidades/avisos/vistas/pagina_notificaciones.dart';
import 'package:app/funcionalidades/avisos/vistas/tarjeta_aviso.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Avisos implements RepositorioAvisos {
  _Avisos(this.alPedir);

  Future<Bandeja> Function() alPedir;
  var todosMarcados = 0;
  final paginasPedidas = <int>[];

  @override
  Future<Bandeja> avisos() => alPedir();

  @override
  Future<List<Aviso>> anteriores(int pagina) async {
    paginasPedidas.add(pagina);
    return const [];
  }

  @override
  Future<void> marcarLeido(int id) async {}

  @override
  Future<void> marcarTodos() async => todosMarcados++;
}

final _ahora = DateTime(2026, 11, 23, 12);

Aviso _aviso(int id, String titulo, DateTime fecha, {bool leido = false}) =>
    Aviso(id: id, titulo: titulo, mensaje: 'Detalle de $titulo', fecha: fecha, leido: leido);

Future<void> _abrir(WidgetTester tester, RepositorioAvisos repositorio) async {
  tester.view.physicalSize = const Size(600, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: TemaApp.claro,
    home: ChangeNotifierProvider(
      create: (_) => AvisosVm(repositorio, reloj: () => _ahora),
      child: const PaginaNotificaciones(),
    ),
  ));
  await tester.pumpAndSettle();
}

Finder _en(String titulo, Finder que) =>
    find.descendant(of: find.ancestor(of: find.text(titulo), matching: find.byType(TarjetaAviso)), matching: que);

const _puntoNoLeido = Key('no-leido');

void main() {
  testWidgets('agrupa por Hoy, Ayer y fecha, y dice cuántos son nuevos (RF-82)', (tester) async {
    await _abrir(
      tester,
      _Avisos(() async => (
            avisos: [
              _aviso(3, 'Aprobada', DateTime(2026, 11, 23, 11, 50)),
              _aviso(2, 'Rechazada', DateTime(2026, 11, 22, 16, 30)),
              _aviso(1, 'Recordatorio', DateTime(2026, 11, 21, 9), leido: true),
            ],
            sinLeer: 2,
          )),
    );

    expect(find.text('NO TE PIERDAS NADA'), findsOneWidget);
    expect(find.text('2 nuevas'), findsOneWidget);
    for (final grupo in ['Hoy', 'Ayer', '21 nov']) {
      expect(find.text(grupo), findsOneWidget);
    }
    expect(_en('Aprobada', find.text('Hace 10 min')), findsOneWidget);
    expect(_en('Aprobada', find.text('Detalle de Aprobada')), findsOneWidget);
    expect(_en('Rechazada', find.text('Hace 19 h')), findsOneWidget);
    expect(_en('Recordatorio', find.text('21 nov · 09:00 h')), findsOneWidget);
    expect(_en('Aprobada', find.byKey(_puntoNoLeido)), findsOneWidget);
    expect(_en('Recordatorio', find.byKey(_puntoNoLeido)), findsNothing);
  });

  testWidgets('"Marcar como leídas" quita los puntos y el contador', (tester) async {
    final repositorio = _Avisos(() async => (avisos: [_aviso(1, 'Uno', _ahora), _aviso(2, 'Dos', _ahora)], sinLeer: 2));
    await _abrir(tester, repositorio);

    await tester.tap(find.text(TextosApp.marcarLeidas));
    await tester.pumpAndSettle();

    expect(repositorio.todosMarcados, 1);
    expect(find.byKey(_puntoNoLeido), findsNothing);
    expect(find.byKey(const Key('punto-avisos')), findsNothing);
    expect(find.text('2 nuevas'), findsNothing);
  });

  testWidgets('sin avisos muestra "Todo al día"', (tester) async {
    await _abrir(tester, _Avisos(() async => (avisos: <Aviso>[], sinLeer: 0)));

    expect(find.text('Todo al día'), findsOneWidget);
    expect(find.text('Aquí verás los avisos de tus eventos.'), findsOneWidget);
    expect(find.text(TextosApp.marcarLeidas), findsNothing);
  });

  testWidgets('si falla la carga ofrece "Reintentar"', (tester) async {
    final repositorio = _Avisos(() async => throw Exception('sin red'));
    await _abrir(tester, repositorio);

    expect(find.text(TextosApp.errorConexion), findsOneWidget);

    repositorio.alPedir = () async => (avisos: [_aviso(1, 'Uno', _ahora)], sinLeer: 1);
    await tester.tap(find.text(TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text('Uno'), findsOneWidget);
  });

  testWidgets('si el servidor no ofrece los avisos, lo dice', (tester) async {
    await _abrir(tester, _Avisos(() async => throw const FuncionNoDisponible()));

    expect(find.text(TextosApp.funcionNoDisponible), findsOneWidget);
  });

  testWidgets('al desplazarse hasta el final pide los avisos más antiguos', (tester) async {
    final repositorio = _Avisos(() async => (avisos: [for (var i = 40; i > 0; i--) _aviso(i, 'Aviso $i', _ahora)], sinLeer: 0));
    await _abrir(tester, repositorio);
    expect(repositorio.paginasPedidas, isEmpty);

    await tester.drag(find.byType(ListView), const Offset(0, -20000));
    await tester.pumpAndSettle();

    expect(repositorio.paginasPedidas, [2]);
  });
}
