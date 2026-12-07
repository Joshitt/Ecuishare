import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Catálogo de recursos. Provisional: elegir equipo y material es la historia 7b.
class PaginaCatalogo extends StatelessWidget {
  const PaginaCatalogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
          tooltip: TextosApp.volver,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(TextosApp.catalogoRecursos),
      ),
      body: const SafeArea(
        child: EstadoVacio(icono: IconosApp.catalogo, titulo: TextosApp.catalogoEnConstruccion),
      ),
    );
  }
}
