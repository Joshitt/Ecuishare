import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../datos/modelos/aviso.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Un aviso de la bandeja (Movil.txt).
class TarjetaAviso extends StatelessWidget {
  const TarjetaAviso(this.aviso, {super.key, required this.ahora, this.alTocar});

  final Aviso aviso;
  final DateTime ahora;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final tenue = textos.bodySmall?.copyWith(color: ColoresApp.textoSecundario);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensiones.radioIlustracion),
        side: const BorderSide(color: ColoresApp.borde),
      ),
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(Dimensiones.espacioM),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: Dimensiones.iconoAviso,
                height: Dimensiones.iconoAviso,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColoresApp.secundario.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Dimensiones.radioM),
                ),
                child: FaIcon(_icono(aviso.tipo), size: Dimensiones.iconoM, color: ColoresApp.secundario),
              ),
              const SizedBox(width: Dimensiones.espacioM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(aviso.titulo, style: textos.titleSmall),
                    const SizedBox(height: Dimensiones.espacioXs),
                    Text(aviso.mensaje, style: tenue, maxLines: 3, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: Dimensiones.espacioM),
                    Text(TextosApp.cuandoLlego(aviso.fecha, ahora), style: tenue),
                  ],
                ),
              ),
              if (!aviso.leido)
                const CircleAvatar(
                  key: Key('no-leido'),
                  radius: Dimensiones.puntoIndicador / 2,
                  backgroundColor: ColoresApp.secundario,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// El diseño distingue confirmación y recordatorio; el resto lleva la campana.
  static FaIconData _icono(String tipo) => switch (tipo) {
        'aprobacion' || 'comprobante_entrega' || 'comprobante_devolucion' => IconosApp.exito,
        'recordatorio_recogida' || 'aviso_devolucion' => IconosApp.horario,
        _ => IconosApp.notificaciones,
      };
}
