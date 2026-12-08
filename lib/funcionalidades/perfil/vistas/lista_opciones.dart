import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Menú del perfil (Movil.txt).
class ListaOpciones extends StatelessWidget {
  const ListaOpciones({super.key, required this.avisosNuevos, required this.alAbrir});

  final int? avisosNuevos;

  /// Abre la ruta de la opción tocada.
  final ValueChanged<String> alAbrir;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final opciones = [
      (IconosApp.perfil, TextosApp.informacionPersonal, 0, Rutas.informacionPersonal),
      (IconosApp.notificaciones, TextosApp.notificaciones, avisosNuevos ?? 0, Rutas.notificaciones),
      (IconosApp.contrasena, TextosApp.seguridad, 0, Rutas.seguridad),
      (IconosApp.ayuda, TextosApp.ayudaSoporte, 0, Rutas.ayuda),
    ];
    return Material(
      color: colores.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensiones.radioMenu),
        side: BorderSide(color: colores.outline),
      ),
      child: Column(
        children: [
          for (final (i, (icono, etiqueta, insignia, ruta)) in opciones.indexed) ...[
            if (i > 0) Divider(color: colores.surfaceContainerHighest),
            _Opcion(icono: icono, etiqueta: etiqueta, insignia: insignia, alTocar: () => alAbrir(ruta)),
          ],
        ],
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.icono, required this.etiqueta, required this.insignia, required this.alTocar});

  final FaIconData icono;
  final String etiqueta;

  /// Número de la píldora; con cero no se muestra.
  final int insignia;

  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: alTocar,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Dimensiones.alturaOpcion),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensiones.espacioM),
          child: Row(
            spacing: Dimensiones.espacioM,
            children: [
              Container(
                width: Dimensiones.cuadroOpcion,
                height: Dimensiones.cuadroOpcion,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colores.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(Dimensiones.radioM),
                ),
                child: FaIcon(icono, size: Dimensiones.iconoS, color: colores.secondary),
              ),
              Expanded(child: Text(etiqueta, style: textos.labelLarge?.copyWith(color: colores.onSurface))),
              if (insignia > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: Dimensiones.insignia, minHeight: Dimensiones.insignia),
                  padding: const EdgeInsets.symmetric(horizontal: Dimensiones.espacioXs),
                  decoration: ShapeDecoration(color: colores.secondary, shape: const StadiumBorder()),
                  child: Text(
                    '$insignia',
                    textAlign: TextAlign.center,
                    style: textos.labelMedium?.copyWith(color: colores.onSecondary, fontWeight: FontWeight.w700),
                  ),
                ),
              FaIcon(IconosApp.verDetalle, size: Dimensiones.iconoS, color: colores.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
