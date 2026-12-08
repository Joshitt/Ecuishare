import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../nucleo/iconos.dart';
import '../../nucleo/rutas.dart';
import '../../nucleo/textos.dart';
import '../contador_avisos_vm.dart';
import 'barra_superior.dart';

/// Barra superior y barra inferior de las pantallas con sesión.
class MarcoNavegacion extends StatefulWidget {
  const MarcoNavegacion({super.key, required this.pestanas});

  final StatefulNavigationShell pestanas;

  @override
  State<MarcoNavegacion> createState() => _MarcoNavegacionState();
}

class _MarcoNavegacionState extends State<MarcoNavegacion> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _contar());
  }

  void _contar() {
    if (mounted) context.read<ContadorAvisosVm>().cargar();
  }

  Future<void> _abrirBandeja() async {
    await context.push(Rutas.notificaciones);
    _contar();
  }

  void _cambiarPestana(int indice) {
    widget.pestanas.goBranch(indice);
    _contar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarraSuperior(
        hayNuevos: context.watch<ContadorAvisosVm>().sinLeer > 0,
        alTocarCampana: _abrirBandeja,
      ),
      body: widget.pestanas,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(),
          NavigationBar(
            selectedIndex: widget.pestanas.currentIndex,
            onDestinationSelected: _cambiarPestana,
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
