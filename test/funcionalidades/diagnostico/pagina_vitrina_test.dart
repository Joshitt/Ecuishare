import 'package:app/datos/modelos/estado_conexion.dart';
import 'package:app/datos/repositorios/repositorio_conexion.dart';
import 'package:app/funcionalidades/diagnostico/diagnostico_vm.dart';
import 'package:app/funcionalidades/diagnostico/vistas/pagina_vitrina.dart';
import 'package:app/nucleo/tema/colores.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _RepositorioFalso implements RepositorioConexion {
  @override
  Future<EstadoConexion> comprobar() async =>
      const EstadoConexion(conectado: true, detalle: 'HTTP 401');
}

Widget _pantalla() => MaterialApp(
      theme: TemaApp.claro,
      home: ChangeNotifierProvider(
        create: (_) => DiagnosticoVm(_RepositorioFalso()),
        child: const PaginaVitrina(),
      ),
    );

void main() {
  testWidgets('la vitrina se dibuja con el tema de la app', (tester) async {
    await tester.pumpWidget(_pantalla());

    expect(find.text(TextosApp.tituloVitrina), findsOneWidget);
    expect(find.text(TextosApp.misEventos), findsOneWidget);

    // La barra superior toma el color primario de colores.dart.
    final contexto = tester.element(find.byType(AppBar));
    expect(Theme.of(contexto).appBarTheme.backgroundColor, ColoresApp.primario);
  });

  testWidgets('el botón de conexión muestra que está conectado', (tester) async {
    await tester.pumpWidget(_pantalla());

    await tester.tap(find.text(TextosApp.probarConexion));
    await tester.pump(); // no pumpAndSettle: la vitrina tiene un indicador de carga infinito
    await tester.pump();

    expect(find.textContaining(TextosApp.conectado), findsOneWidget);
  });
}
