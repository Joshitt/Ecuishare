import 'package:flutter/material.dart';

import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Mis eventos. Por ahora solo el saludo y el estado vacío; la lista real llega en la historia #6.
class PaginaMisEventos extends StatelessWidget {
  const PaginaMisEventos({super.key, required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(Dimensiones.espacioL),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(TextosApp.saludo(nombre), style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            const Expanded(
              child: EstadoVacio(
                icono: IconosApp.misEventos,
                titulo: TextosApp.sinEventosTitulo,
                mensaje: TextosApp.sinEventosMensaje,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
