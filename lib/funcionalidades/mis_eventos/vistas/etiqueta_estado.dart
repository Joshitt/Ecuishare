import 'package:flutter/material.dart';

import '../../../datos/modelos/evento.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Píldora con el estado de un evento (RF-43.1).
class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado(this.estado, {super.key});

  final EstadoEvento estado;

  @override
  Widget build(BuildContext context) {
    final (texto, color) = switch (estado) {
      EstadoEvento.pendiente => (TextosApp.estadoPendiente, ColoresApp.advertencia),
      EstadoEvento.enArbitraje => (TextosApp.estadoEnArbitraje, ColoresApp.advertencia),
      EstadoEvento.confirmado => (TextosApp.estadoConfirmado, ColoresApp.exito),
      EstadoEvento.enPrestamo => (TextosApp.estadoEnPrestamo, ColoresApp.exito),
      EstadoEvento.devuelto => (TextosApp.estadoDevuelto, ColoresApp.neutro),
      EstadoEvento.cancelado => (TextosApp.estadoCancelado, ColoresApp.error),
      EstadoEvento.rechazado => (TextosApp.estadoRechazado, ColoresApp.error),
      EstadoEvento.expirado => (TextosApp.estadoExpirado, ColoresApp.error),
      EstadoEvento.noRecogido => (TextosApp.estadoNoRecogido, ColoresApp.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensiones.espacioM, vertical: Dimensiones.espacioXs),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensiones.radioXl)),
      child: Text(
        texto.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              // Sobre el amarillo de advertencia, el blanco no se lee.
              color: color == ColoresApp.advertencia ? ColoresApp.texto : ColoresApp.sobreColor,
            ),
      ),
    );
  }
}
