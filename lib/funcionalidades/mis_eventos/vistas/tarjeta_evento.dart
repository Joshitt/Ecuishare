import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../datos/modelos/evento.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import 'etiqueta_estado.dart';

/// Un evento en la lista. La [destacada] es la del próximo evento (Movil.txt).
class TarjetaEvento extends StatelessWidget {
  const TarjetaEvento(this.evento, {super.key, this.destacada = false, this.alTocar});

  final Evento evento;
  final bool destacada;

  /// Abre el detalle (RF-43.3).
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final color = destacada ? ColoresApp.sobreColor : ColoresApp.texto;
    final tenue = destacada ? ColoresApp.sobreColor.withValues(alpha: 0.7) : ColoresApp.textoSecundario;
    final nombre = destacada ? textos.headlineMedium : textos.titleMedium;

    final radio = BorderRadius.circular(Dimensiones.radioXl);
    // Material e Ink para que se vea la respuesta al toque sobre el color de la tarjeta.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: alTocar,
        borderRadius: radio,
        child: Ink(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          decoration: BoxDecoration(
            color: destacada ? ColoresApp.primario : ColoresApp.superficie,
            borderRadius: radio,
            border: destacada ? null : Border.all(color: ColoresApp.borde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EtiquetaEstado(evento.estado),
                  _BloqueFecha(evento.inicio, color: color, destacada: destacada),
                ],
              ),
              if (destacada) Text(TextosApp.tuProximoEvento, style: textos.bodySmall?.copyWith(color: tenue)),
              const SizedBox(height: Dimensiones.espacioXs),
              Text(evento.nombre, maxLines: 2, overflow: TextOverflow.ellipsis, style: nombre?.copyWith(color: color)),
              const SizedBox(height: Dimensiones.espacioS),
              _Dato(IconosApp.horario, TextosApp.horario(evento.inicio, evento.fin), color: color, colorIcono: tenue),
              const SizedBox(height: Dimensiones.espacioXs),
              Row(
                children: [
                  Expanded(
                    child: evento.lugar.isEmpty
                        ? const SizedBox.shrink()
                        : _Dato(IconosApp.lugar, evento.lugar, color: color, colorIcono: tenue),
                  ),
                  FaIcon(IconosApp.verDetalle, size: Dimensiones.iconoS, color: tenue),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BloqueFecha extends StatelessWidget {
  const _BloqueFecha(this.fecha, {required this.color, required this.destacada});

  final DateTime fecha;
  final Color color;
  final bool destacada;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Container(
      // Mínimos y no fijos: con la letra grande del teléfono, el recuadro crece.
      constraints: const BoxConstraints(minWidth: Dimensiones.bloqueFecha, minHeight: Dimensiones.bloqueFecha),
      padding: const EdgeInsets.all(Dimensiones.espacioXs),
      decoration: BoxDecoration(
        color: destacada ? ColoresApp.sobreColor.withValues(alpha: 0.12) : ColoresApp.fondoSuave,
        borderRadius: BorderRadius.circular(Dimensiones.radioM),
      ),
      child: Column(
        children: [
          Text('${fecha.day}', style: textos.titleLarge?.copyWith(color: color)),
          Text(TextosApp.mesCorto(fecha).toUpperCase(), style: textos.labelMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.icono, this.texto, {required this.color, required this.colorIcono});

  final FaIconData icono;
  final String texto;
  final Color color;
  final Color colorIcono;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FaIcon(icono, size: Dimensiones.iconoS, color: colorIcono),
        const SizedBox(width: Dimensiones.espacioS),
        Expanded(child: Text(texto, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color))),
      ],
    );
  }
}
