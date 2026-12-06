import 'package:flutter/material.dart';

import '../../nucleo/config/configuracion.dart';
import '../../nucleo/tema/colores.dart';
import '../../nucleo/textos.dart';

/// Muestra a qué servidor apunta esta instalación, p. ej.
/// "Entorno: pruebas-vps · 69.6.203.178". En producción no se muestra.
class EtiquetaEntorno extends StatelessWidget {
  const EtiquetaEntorno({super.key});

  @override
  Widget build(BuildContext context) {
    if (Configuracion.esProduccion) return const SizedBox.shrink();
    return Text(
      '${TextosApp.entorno}: ${Configuracion.entorno} · ${Configuracion.servidor}',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ColoresApp.textoSecundario),
      textAlign: TextAlign.center,
    );
  }
}
