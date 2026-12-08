import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'nucleo/rutas.dart';
import 'nucleo/tema/tema.dart';
import 'nucleo/textos.dart';

/// Raíz visual de la app: aplica el tema y la navegación.
class AppEcuishare extends StatefulWidget {
  const AppEcuishare({super.key});

  @override
  State<AppEcuishare> createState() => _AppEcuishareState();
}

class _AppEcuishareState extends State<AppEcuishare> {
  // Se crea una sola vez para no reiniciar la navegación en cada redibujo.
  late final GoRouter _enrutador = crearEnrutador();

  @override
  void dispose() {
    _enrutador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: TextosApp.nombreApp,
      debugShowCheckedModeBanner: false,
      theme: TemaApp.claro,
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _enrutador,
    );
  }
}
