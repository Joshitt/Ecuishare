import 'package:flutter/material.dart';

import '../../../datos/modelos/perfil.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Avatar con iniciales, nombre, correo y los dos conteos (Movil.txt, "Perfil").
class TarjetaCuenta extends StatelessWidget {
  const TarjetaCuenta({super.key, required this.perfil, required this.eventosProximos, required this.avisosNuevos});

  final Perfil perfil;
  final int? eventosProximos;
  final int? avisosNuevos;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(Dimensiones.espacioM),
      decoration: BoxDecoration(
        color: colores.surface,
        border: Border.all(color: colores.outline),
        borderRadius: BorderRadius.circular(Dimensiones.radioXl),
      ),
      child: Column(
        children: [
          Row(
            spacing: Dimensiones.espacioM,
            children: [
              CircleAvatar(
                radius: Dimensiones.avatar / 2,
                backgroundColor: colores.primary,
                child: Text(perfil.iniciales, style: textos.headlineSmall?.copyWith(color: colores.onPrimary)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(perfil.nombreCompleto, style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    Text(perfil.correo, style: textos.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: Dimensiones.espacioL, color: colores.surfaceContainerHighest),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: _Dato(numero: eventosProximos, etiqueta: TextosApp.eventosProximos)),
                const VerticalDivider(width: Dimensiones.espacioM),
                Expanded(child: _Dato(numero: avisosNuevos, etiqueta: TextosApp.avisosNuevos)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.numero, required this.etiqueta});

  final int? numero;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Dimensiones.espacioXs,
      children: [
        Text(
          numero?.toString() ?? TextosApp.sinDato,
          style: textos.titleMedium?.copyWith(color: colores.primary, fontWeight: FontWeight.w700),
        ),
        Text(etiqueta, style: textos.bodySmall),
      ],
    );
  }
}
