import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/vistas/pagina_detalle_evento.dart';
import 'package:app/nucleo/iconos.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Con sesión guardada: la app arranca directamente en Mis eventos.
class _RepositorioFalso implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async =>
      const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

final _manana = DateTime.now().add(const Duration(days: 1));

final _evento = Evento(
  id: 12,
  nombre: 'Encuentro',
  lugar: 'Sala 01',
  inicio: _manana,
  fin: _manana.add(const Duration(hours: 2)),
  devolucion: _manana.add(const Duration(hours: 3)),
  estado: EstadoEvento.confirmado,
);

class _UnEvento implements RepositorioEventos, RepositorioDetalleEvento {
  final pedidos = <int>[];

  @override
  Future<List<Evento>> misEventos() async => [_evento];

  @override
  Future<DetalleEvento> detalle(int id) async {
    pedidos.add(id);
    return DetalleEvento(evento: _evento, objetivo: 'Compartir proyectos', recogida: _manana, partes: const []);
  }
}

void main() {
  testWidgets('tocar un evento abre su detalle, y volver regresa a la lista', (tester) async {
    final eventos = _UnEvento();
    await tester.pumpWidget(MaterialApp.router(
      theme: TemaApp.claro,
      routerConfig: crearEnrutador(autenticacion: _RepositorioFalso(), eventos: eventos, detalle: eventos),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Encuentro'));
    await tester.pumpAndSettle();

    expect(eventos.pedidos, [12]);
    expect(find.text('Compartir proyectos'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byTooltip(TextosApp.volver));
    await tester.pumpAndSettle();

    expect(find.byType(PaginaDetalleEvento), findsNothing);
    expect(find.text('¡HOLA, USUARIO!'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is FaIcon && w.icon == IconosApp.verDetalle.data), findsOneWidget);
  });
}
