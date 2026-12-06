import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../nucleo/tema/colores.dart';
import '../../nucleo/tema/dimensiones.dart';

/// Mensaje centrado para listas vacías o errores de carga:
/// ilustración, título, explicación y una acción opcional.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    this.mensaje,
    this.accion,
  });

  final FaIconData icono;
  final String titulo;
  final String? mensaje;

  /// Por ejemplo, un `BotonApp` para reintentar.
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensiones.espacioL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(icono, size: Dimensiones.iconoIlustracion, color: ColoresApp.borde),
            const SizedBox(height: Dimensiones.espacioL),
            Text(titulo, style: textos.headlineSmall, textAlign: TextAlign.center),
            if (mensaje != null) ...[
              const SizedBox(height: Dimensiones.espacioS),
              Text(
                mensaje!,
                style: textos.bodyMedium?.copyWith(color: ColoresApp.textoSecundario),
                textAlign: TextAlign.center,
              ),
            ],
            if (accion != null) ...[
              const SizedBox(height: Dimensiones.espacioL),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}
