import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../nucleo/iconos.dart';
import '../../nucleo/tema/colores.dart';
import '../../nucleo/tema/dimensiones.dart';

enum TipoAviso { exito, error, advertencia }

/// Aviso en línea dentro de un formulario o pantalla (no flotante).
class AvisoLinea extends StatelessWidget {
  const AvisoLinea({super.key, required this.mensaje, this.tipo = TipoAviso.error});

  final String mensaje;
  final TipoAviso tipo;

  @override
  Widget build(BuildContext context) {
    final (color, icono) = switch (tipo) {
      TipoAviso.exito => (ColoresApp.exito, IconosApp.exito),
      TipoAviso.error => (ColoresApp.error, IconosApp.error),
      TipoAviso.advertencia => (ColoresApp.advertencia, IconosApp.advertencia),
    };
    return Container(
      padding: const EdgeInsets.all(Dimensiones.espacioM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensiones.radioS),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FaIcon(icono, size: Dimensiones.iconoM, color: color),
          const SizedBox(width: Dimensiones.espacioM),
          Expanded(child: Text(mensaje, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
