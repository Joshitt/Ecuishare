import 'package:app/datos/modelos/area_asignada.dart';
import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/nueva_solicitud.dart';
import 'package:app/datos/modelos/recurso.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/nuevo_evento/vistas/campo_seleccion.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _ConSesion implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async => const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

/// Lo registrado aparece después en Mis eventos, como en el servidor.
class _Eventos implements RepositorioEventos, RepositorioNuevaSolicitud {
  final _eventos = <Evento>[];

  @override
  Future<List<Evento>> misEventos() async => List.of(_eventos);

  @override
  Future<void> registrar(NuevaSolicitud s, {required String clave}) async => _eventos.add(Evento(
        id: 1,
        nombre: s.nombre,
        lugar: s.espacio.nombre,
        inicio: s.inicio,
        fin: s.fin,
        devolucion: s.devolucion,
        estado: EstadoEvento.pendiente,
      ));

  /// Cuántas unidades de menos hay respecto a lo pedido.
  int faltan = 0;

  @override
  Future<List<List<AreaAsignada>>> reparto(NuevaSolicitud solicitud) async => [
        for (final eleccion in solicitud.elegidos)
          [AreaAsignada(nombre: 'Logística', cantidad: eleccion.cantidad - faltan)],
      ];
}

class _Catalogo implements RepositorioCatalogo, RepositorioRecursos {
  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async =>
      const [Espacio(id: 1, nombre: 'Sala 01')];

  @override
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion) async =>
      const [Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 5)];
}

Future<void> _tocar(WidgetTester tester, Finder donde) async {
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

/// Abre la app, llena el formulario y deja una silla elegida en el catálogo.
Future<void> _hastaElegir(WidgetTester tester, _Eventos eventos) async {
  tester.view.physicalSize = const Size(600, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final manana = DateTime.now().add(const Duration(days: 1));
  // En el orden en que se tocan: inicio, fin, recogida y devolución.
  final fechas = [manana, manana.add(const Duration(hours: 2)), manana, manana.add(const Duration(hours: 2))];
  final catalogo = _Catalogo();
  await tester.pumpWidget(MaterialApp.router(
    theme: TemaApp.claro,
    routerConfig: crearEnrutador(
      autenticacion: _ConSesion(),
      eventos: eventos,
      catalogo: catalogo,
      recursos: catalogo,
      solicitudes: eventos,
      elegirFecha: (_, _) async => fechas.removeAt(0),
    ),
  ));
  await tester.pumpAndSettle();

  Future<void> tocar(Finder donde) => _tocar(tester, donde);

  await tocar(find.widgetWithText(FilledButton, TextosApp.anadirEvento));
  await tester.enterText(find.widgetWithText(TextField, TextosApp.nombreEvento), 'Encuentro');
  await tester.enterText(find.widgetWithText(TextField, TextosApp.objetivo), 'Compartir proyectos');
  await tester.enterText(find.widgetWithText(TextField, TextosApp.justificacion), 'Fin de semestre');
  await tester.pump();
  for (final etiqueta in [TextosApp.inicioEvento, TextosApp.finEvento, TextosApp.recogida, TextosApp.devolucion]) {
    await tocar(find.widgetWithText(CampoSeleccion, etiqueta));
  }
  await tocar(find.widgetWithText(CampoSeleccion, TextosApp.espacio));
  await tocar(find.text('Sala 01'));
  await tocar(find.text(TextosApp.continuar));
  await tocar(find.byTooltip(TextosApp.pedirUnaMas));
}

void main() {
  testWidgets('al confirmar regresa a Mis eventos con el aviso y el evento Pendiente', (tester) async {
    await _hastaElegir(tester, _Eventos());
    Future<void> tocar(Finder donde) => _tocar(tester, donde);

    // Volver al formulario y avanzar otra vez no pierde lo elegido.
    await tocar(find.byTooltip(TextosApp.volver));
    await tocar(find.text(TextosApp.continuar));
    expect(find.text('1'), findsOneWidget);

    await tocar(find.text(TextosApp.continuar));
    await tocar(find.text(TextosApp.confirmarSolicitud));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(TextosApp.solicitudEnviada), findsOneWidget);
    expect(find.text('Encuentro'), findsOneWidget);
    expect(find.text(TextosApp.estadoPendiente.toUpperCase()), findsOneWidget);
  });

  testWidgets('cancelar por faltante regresa a Mis eventos y no conserva lo capturado (RF-67)', (tester) async {
    final eventos = _Eventos()..faltan = 1;
    await _hastaElegir(tester, eventos);
    await _tocar(tester, find.text(TextosApp.continuar));

    await _tocar(tester, find.text(TextosApp.cancelarSolicitud));
    await _tocar(tester, find.widgetWithText(TextButton, TextosApp.cancelarSolicitud).last);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(TextosApp.solicitudEnviada), findsNothing);
    expect(await eventos.misEventos(), isEmpty);
    await _tocar(tester, find.widgetWithText(FilledButton, TextosApp.anadirEvento));
    expect(find.text('Encuentro'), findsNothing);
  });
}
