import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../nucleo/iconos.dart';
import '../../nucleo/textos.dart';

/// Barra inferior de las pantallas con sesión.
class MarcoNavegacion extends StatelessWidget {
  const MarcoNavegacion({super.key, required this.pestanas});

  final StatefulNavigationShell pestanas;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pestanas,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(),
          NavigationBar(
            selectedIndex: pestanas.currentIndex,
            onDestinationSelected: pestanas.goBranch,
            destinations: const [
              NavigationDestination(icon: FaIcon(IconosApp.misEventos), label: TextosApp.misEventos),
              NavigationDestination(icon: FaIcon(IconosApp.escanearQr), label: TextosApp.qr),
              NavigationDestination(icon: FaIcon(IconosApp.perfil), label: TextosApp.perfil),
            ],
          ),
        ],
      ),
    );
  }
}
