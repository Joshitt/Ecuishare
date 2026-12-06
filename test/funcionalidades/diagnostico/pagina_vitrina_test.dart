import 'package:app/funcionalidades/diagnostico/vistas/pagina_vitrina.dart';
import 'package:app/nucleo/tema/colores.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la vitrina se dibuja con el tema de la app', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: TemaApp.claro, home: const PaginaVitrina()));

    expect(find.text(TextosApp.tituloVitrina), findsOneWidget);
    expect(find.text(TextosApp.misEventos), findsOneWidget);

    // La barra superior toma el color primario de colores.dart.
    final contexto = tester.element(find.byType(AppBar));
    expect(Theme.of(contexto).appBarTheme.backgroundColor, ColoresApp.primario);
  });
}
