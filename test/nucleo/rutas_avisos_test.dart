import 'package:app/datos/modelos/aviso.dart';
import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/perfil.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_avisos.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/funcionalidades/avisos/vistas/pagina_notificaciones.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_detalle_evento.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Con sesión guardada: la app arranca directamente en Mis eventos.
class _Autenticacion implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async => const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => const [];
}

/// El detalle solo importa como destino: su contenido se prueba aparte.
class _Detalle implements RepositorioDetalleEvento {
  final pedidos = <int>[];

  @override
  Future<DetalleEvento> detalle(int id) async {
    pedidos.add(id);
    throw const FuncionNoDisponible();
  }
}

class _Avisos implements RepositorioAvisos {
  _Avisos(this.sinLeer, [this.lista = const []]);

  int sinLeer;
  final List<Aviso> lista;
  final marcados = <int>[];

  @override
  Future<Bandeja> avisos() async => (avisos: lista, sinLeer: sinLeer);

  @override
  Future<List<Aviso>> anteriores(int pagina) async => const [];

  @override
  Future<void> marcarLeido(int id) async => marcados.add(id);

  @override
  Future<void> marcarTodos() async {}
}

class _Cuenta implements RepositorioPerfil {
  @override
  Future<Perfil> miPerfil() async => const Perfil(nombre: 'Lucía', apellidos: 'Ramírez', correo: 'lucia@correo.com');
}

const _punto = Key('punto-avisos');

Aviso _aviso(int id, String titulo, {int? eventoId}) =>
    Aviso(id: id, titulo: titulo, mensaje: titulo, fecha: DateTime.now(), leido: false, eventoId: eventoId);

Future<void> _tocar(WidgetTester tester, Finder donde) async {
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

Future<void> _abrir(WidgetTester tester, RepositorioAvisos avisos, {RepositorioDetalleEvento? detalle}) async {
  await tester.pumpWidget(MaterialApp.router(
    theme: TemaApp.claro,
    routerConfig: crearEnrutador(autenticacion: _Autenticacion(), eventos: _SinEventos(), avisos: avisos, detalle: detalle),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('la campana muestra el punto cuando hay avisos sin leer', (tester) async {
    await _abrir(tester, _Avisos(2));

    expect(find.widgetWithText(AppBar, TextosApp.nombreApp), findsOneWidget);
    expect(find.byTooltip(TextosApp.notificaciones), findsOneWidget);
    expect(find.byKey(_punto), findsOneWidget);
  });

  testWidgets('sin avisos pendientes la campana no lleva punto', (tester) async {
    await _abrir(tester, _Avisos(0));

    expect(find.byTooltip(TextosApp.notificaciones), findsOneWidget);
    expect(find.byKey(_punto), findsNothing);
  });

  testWidgets('tocar un aviso lo marca como leído y abre su evento', (tester) async {
    final avisos = _Avisos(1, [_aviso(8, 'Aprobada', eventoId: 25)]);
    final detalle = _Detalle();
    await _abrir(tester, avisos, detalle: detalle);

    await _tocar(tester, find.byTooltip(TextosApp.notificaciones));
    expect(find.byType(PaginaNotificaciones), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await _tocar(tester, find.text('Aprobada').first);

    expect(avisos.marcados, [8]);
    expect(detalle.pedidos, [25]);
    expect(find.byType(PaginaDetalleEvento), findsOneWidget);
  });

  testWidgets('un aviso sin evento solo se marca como leído', (tester) async {
    final avisos = _Avisos(1, [_aviso(9, 'General')]);
    await _abrir(tester, avisos);

    await _tocar(tester, find.byTooltip(TextosApp.notificaciones));
    await _tocar(tester, find.text('General').first);

    expect(avisos.marcados, [9]);
    expect(find.byType(PaginaNotificaciones), findsOneWidget);
    expect(find.byKey(const Key('no-leido')), findsNothing);
    expect(find.byKey(_punto), findsNothing);
  });

  testWidgets('al volver de la bandeja se actualiza la campana', (tester) async {
    final avisos = _Avisos(1);
    await _abrir(tester, avisos);
    expect(find.byKey(_punto), findsOneWidget);

    await _tocar(tester, find.byTooltip(TextosApp.notificaciones));
    avisos.sinLeer = 0;
    await _tocar(tester, find.byTooltip(TextosApp.volver));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(_punto), findsNothing);
  });

  testWidgets('Perfil lleva una sola barra, muestra los avisos sin leer y abre la bandeja', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      // Ancha: la fuente de las pruebas ocupa mucho más que Roboto.
      ..physicalSize = const Size(600, 1000);
    addTearDown(tester.view.reset);
    final avisos = _Avisos(4);
    await tester.pumpWidget(MaterialApp.router(
      theme: TemaApp.claro,
      routerConfig: crearEnrutador(
        autenticacion: _Autenticacion(),
        eventos: _SinEventos(),
        avisos: avisos,
        perfil: _Cuenta(),
      ),
    ));
    await tester.pumpAndSettle();
    await _tocar(tester, find.widgetWithText(NavigationDestination, TextosApp.perfil));

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('4'), findsNWidgets(2)); // la tarjeta y la insignia

    await _tocar(tester, find.widgetWithText(InkWell, TextosApp.notificaciones));
    expect(find.byType(PaginaNotificaciones), findsOneWidget);

    avisos.sinLeer = 0;
    await _tocar(tester, find.byTooltip(TextosApp.volver));

    expect(find.byKey(_punto), findsNothing);
    expect(find.text('4'), findsNothing);
  });
}
