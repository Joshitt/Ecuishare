import 'package:flutter/material.dart';

import '../../nucleo/tema/dimensiones.dart';

/// Tarjeta estándar: fondo blanco, borde suave y relleno uniforme.
/// Con [alTocar] se vuelve presionable.
class TarjetaApp extends StatelessWidget {
  const TarjetaApp({super.key, required this.child, this.alTocar});

  final Widget child;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(Dimensiones.espacioM),
          child: child,
        ),
      ),
    );
  }
}
