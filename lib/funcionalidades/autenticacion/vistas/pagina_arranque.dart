import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/textos.dart';
import '../arranque_vm.dart';

/// Pantalla de carga al abrir la app, para que el inicio de sesión no parpadee (RF-09).
class PaginaArranque extends StatefulWidget {
  const PaginaArranque({super.key});

  @override
  State<PaginaArranque> createState() => _PaginaArranqueState();
}

class _PaginaArranqueState extends State<PaginaArranque> {
  @override
  void initState() {
    super.initState();
    // Tras el primer dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) => _recuperar());
  }

  Future<void> _recuperar() async {
    final vm = context.read<ArranqueVm>();
    await vm.recuperar();
    if (!mounted) return;
    switch (vm.estado) {
      case EstadoArranque.conSesion:
        context.go(Rutas.misEventos, extra: vm.sesion!.nombre);
      case EstadoArranque.sinSesion:
        context.go(Rutas.inicio);
      case EstadoArranque.cargando || EstadoArranque.error:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallo = context.watch<ArranqueVm>().estado == EstadoArranque.error;
    return Scaffold(
      body: fallo
          ? EstadoVacio(
              icono: IconosApp.sinConexion,
              titulo: TextosApp.errorConexion,
              accion: BotonApp(texto: TextosApp.reintentar, alPresionar: _recuperar),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
