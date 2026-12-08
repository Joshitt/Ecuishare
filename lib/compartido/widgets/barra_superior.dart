import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../nucleo/iconos.dart';
import '../../nucleo/tema/colores.dart';
import '../../nucleo/tema/dimensiones.dart';
import '../../nucleo/textos.dart';

/// Barra "Ecuishare" con la campana de notificaciones (Movil.txt).
class BarraSuperior extends StatelessWidget implements PreferredSizeWidget {
  const BarraSuperior({super.key, required this.hayNuevos, required this.alTocarCampana, this.alVolver});

  final bool hayNuevos;
  final VoidCallback? alTocarCampana;

  /// Con valor muestra la flecha de regreso.
  final VoidCallback? alVolver;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: alVolver == null
          ? null
          : IconButton(tooltip: TextosApp.volver, onPressed: alVolver, icon: const FaIcon(IconosApp.volver)),
      title: const Text(TextosApp.nombreApp),
      actions: [
        IconButton(
          tooltip: TextosApp.notificaciones,
          onPressed: alTocarCampana,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const FaIcon(IconosApp.notificaciones),
              if (hayNuevos)
                const Positioned(
                  key: Key('punto-avisos'),
                  right: -Dimensiones.espacioXs / 2,
                  top: -Dimensiones.espacioXs / 2,
                  child: CircleAvatar(radius: Dimensiones.puntoIndicador / 2, backgroundColor: ColoresApp.acento),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
