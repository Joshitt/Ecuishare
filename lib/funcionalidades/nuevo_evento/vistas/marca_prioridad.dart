import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';

/// Marca lo que no está libre pero se puede pedir por prioridad (RF-92). No dice quién lo tiene.
class MarcaPrioridad extends StatelessWidget {
  const MarcaPrioridad(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FaIcon(IconosApp.prioridad, size: Dimensiones.iconoS, color: ColoresApp.prioridad),
          const SizedBox(width: Dimensiones.espacioXs),
          Flexible(
            child: Text(texto, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ColoresApp.prioridad)),
          ),
        ],
      );
}
