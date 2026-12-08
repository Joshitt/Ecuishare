import 'package:app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('los componentes del sistema (calendario, reloj) salen en español', (tester) async {
    await tester.pumpWidget(const AppEcuishare());

    final contexto = tester.element(find.byType(Scaffold).first);

    expect(Localizations.localeOf(contexto), const Locale('es', 'MX'));
    expect(MaterialLocalizations.of(contexto).cancelButtonLabel, 'Cancelar');
  });
}
