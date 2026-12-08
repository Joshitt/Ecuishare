import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Menú del perfil (Movil.txt). Las pantallas de cada opción llegan en sus historias.
class ListaOpciones extends StatelessWidget {
  const ListaOpciones({super.key, required this.avisosNuevos, required this.alAbrirNotificaciones});

  final int? avisosNuevos;
  final VoidCallback alAbrirNotificaciones;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final opciones = [
      (IconosApp.perfil, TextosApp.informacionPersonal, 0, null),
      (IconosApp.notificaciones, TextosApp.notificaciones, avisosNuevos ?? 0, alAbrirNotificaciones),
      (IconosApp.contrasena, TextosApp.seguridad, 0, null),
      (IconosApp.ayuda, TextosApp.ayudaSoporte, 0, null),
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
          for (final (i, (icono, etiqueta, insignia, alTocar)) in opciones.indexed) ...[
            if (i > 0) Divider(color: colores.surfaceContainerHighest),
            _Opcion(icono: icono, etiqueta: etiqueta, insignia: insignia, alTocar: alTocar),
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

  /// `null` mientras su pantalla no exista.
  final VoidCallback? alTocar;

  void _noDisponible(BuildContext context) => ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text(TextosApp.funcionNoDisponible)));

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: alTocar ?? () => _noDisponible(context),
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
