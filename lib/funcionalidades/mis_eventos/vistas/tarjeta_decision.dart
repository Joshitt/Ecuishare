import 'package:flutter/material.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/detalle_evento.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Pregunta qué hacer cuando otro canceló o desplazó unidades (RF-47).
class TarjetaDecision extends StatelessWidget {
  const TarjetaDecision(
    this.cambios, {
    super.key,
    required this.enviando,
    required this.alContinuar,
    required this.alCancelar,
  });

  final List<CambioPorDecidir> cambios;
  final bool enviando;
  final VoidCallback alContinuar;

  /// Nulo cuando el evento ya no admite cancelaciones.
  final VoidCallback? alCancelar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return TarjetaApp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(TextosApp.teQuitaronUnidades, style: textos.titleMedium),
          // Varios desplazamientos traen el mismo motivo: se dice una vez.
          for (final motivo in {for (final cambio in cambios) cambio.motivo}) ...[
            const SizedBox(height: Dimensiones.espacioS),
            AvisoLinea(mensaje: TextosApp.motivoDelCambio(motivo), tipo: TipoAviso.advertencia),
          ],
          const SizedBox(height: Dimensiones.espacioS),
          Text(
            TextosApp.sinRespuestaSeMantiene,
            style: textos.bodySmall?.copyWith(color: ColoresApp.textoSecundario),
          ),
          const SizedBox(height: Dimensiones.espacioM),
          BotonApp(texto: TextosApp.continuarConLoDemas, cargando: enviando, alPresionar: alContinuar),
          if (alCancelar != null) ...[
            const SizedBox(height: Dimensiones.espacioS),
            BotonApp(texto: TextosApp.cancelarEvento, tipo: TipoBoton.peligro, alPresionar: enviando ? null : alCancelar),
          ],
        ],
      ),
    );
  }
}
