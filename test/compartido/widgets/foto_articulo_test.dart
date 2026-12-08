import 'dart:convert';
import 'dart:typed_data';

import 'package:app/compartido/widgets/foto_articulo.dart';
import 'package:app/nucleo/iconos.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// PNG de 1x1.
final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

Future<void> _dibujar(WidgetTester tester, String? url, Future<Uint8List?> Function(String) cargar) async {
  await tester.pumpWidget(MaterialApp(
    theme: TemaApp.claro,
    home: Scaffold(body: FotoArticulo(url: url, icono: IconosApp.equipo, cargar: cargar)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra la foto del artículo', (tester) async {
    await _dibujar(tester, '/api/v1/articulos/5/foto', (_) async => _png);

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(FaIcon), findsNothing);
  });

  testWidgets('sin foto muestra el icono y no pide nada', (tester) async {
    await _dibujar(tester, null, (_) async => fail('no debía pedirse'));

    expect(find.byType(FaIcon), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('si no se pudo descargar, deja el icono', (tester) async {
    await _dibujar(tester, '/api/v1/articulos/5/foto', (_) async => null);

    expect(find.byType(FaIcon), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
