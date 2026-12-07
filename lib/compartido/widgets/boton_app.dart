import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../nucleo/tema/colores.dart';
import '../../nucleo/tema/dimensiones.dart';

enum TipoBoton { primario, secundario, texto, peligro }

/// Botón estándar de la app. El estilo viene del tema; aquí solo se elige el
/// tipo. Con [cargando] muestra un indicador y no se puede presionar.
class BotonApp extends StatelessWidget {
  const BotonApp({
    super.key,
    required this.texto,
    required this.alPresionar,
    this.tipo = TipoBoton.primario,
    this.icono,
    this.cargando = false,
  });

  final String texto;
  final VoidCallback? alPresionar;
  final TipoBoton tipo;
  final FaIconData? icono;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    final accion = cargando ? null : alPresionar;
    final contenido = cargando
        ? const SizedBox.square(
            dimension: Dimensiones.iconoM,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[
                FaIcon(icono, size: Dimensiones.iconoS),
                const SizedBox(width: Dimensiones.espacioS),
              ],
              Flexible(child: Text(texto, overflow: TextOverflow.ellipsis)),
            ],
          );

    return switch (tipo) {
      TipoBoton.primario => FilledButton(onPressed: accion, child: contenido),
      TipoBoton.secundario => OutlinedButton(onPressed: accion, child: contenido),
      TipoBoton.texto => TextButton(onPressed: accion, child: contenido),
      // Acción que saca al usuario o deshace algo (p. ej. "Cerrar sesión", Movil.txt).
      TipoBoton.peligro => OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: ColoresApp.error,
            backgroundColor: ColoresApp.superficie,
            side: const BorderSide(color: ColoresApp.borde),
            minimumSize: const Size.fromHeight(Dimensiones.alturaBotonAmplio),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensiones.radioL)),
          ),
          onPressed: accion,
          child: contenido,
        ),
    };
  }
}
