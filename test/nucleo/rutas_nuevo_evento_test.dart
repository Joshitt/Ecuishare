import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/evento.dart';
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

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => const [];
}

class _UnaSala implements RepositorioCatalogo {
  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async =>
      const [Espacio(id: 1, nombre: 'Sala 01')];
}

class _SinRecursos implements RepositorioRecursos {
  @override
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion) async => const [];
}

void main() {
  testWidgets('de Mis eventos al formulario y al catálogo; al volver se conservan los datos', (tester) async {
    tester.view.physicalSize = const Size(600, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final manana = DateTime.now().add(const Duration(days: 1));
    // En el orden en que se tocan: inicio, fin, recogida y devolución.
    final fechas = [manana, manana.add(const Duration(hours: 2)), manana, manana.add(const Duration(hours: 2))];
    await tester.pumpWidget(MaterialApp.router(
      theme: TemaApp.claro,
      routerConfig: crearEnrutador(
        autenticacion: _RepositorioFalso(),
        eventos: _SinEventos(),
        catalogo: _UnaSala(),
        recursos: _SinRecursos(),
        elegirFecha: (_, _) async => fechas.removeAt(0),
      ),
    ));
    await tester.pumpAndSettle();

    Future<void> tocar(Finder donde) async {
      await tester.tap(donde);
      await tester.pumpAndSettle();
    }

    await tocar(find.widgetWithText(FilledButton, TextosApp.anadirEvento));
    expect(find.byType(NavigationBar), findsNothing);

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

    expect(find.text(TextosApp.catalogoRecursos), findsOneWidget);

    await tocar(find.byTooltip(TextosApp.volver));

    expect(find.text('Encuentro'), findsOneWidget);
    expect(find.text('Sala 01'), findsOneWidget);

    await tocar(find.byTooltip(TextosApp.volver));
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
