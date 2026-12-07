import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/recurso.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import 'marca_prioridad.dart';

/// Un recurso del catálogo: por cantidad se indica cuántos; por unidad, una casilla.
/// Al tocarla se muestran completas sus características.
class TarjetaRecurso extends StatefulWidget {
  const TarjetaRecurso(this.recurso, {super.key, required this.cantidad, required this.alCambiar});

  final Recurso recurso;
  final int cantidad;
  final ValueChanged<int> alCambiar;

  @override
  State<TarjetaRecurso> createState() => _TarjetaRecursoState();
}

class _TarjetaRecursoState extends State<TarjetaRecurso> {
  bool _completa = false;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final recurso = widget.recurso;
    final secundario = textos.bodySmall?.copyWith(color: ColoresApp.textoSecundario);
    final esMaterial = recurso.tipo == TipoRecurso.material;
    return TarjetaApp(
      alTocar: () => setState(() => _completa = !_completa),
      child: Row(
        children: [
          Container(
            width: Dimensiones.bloqueIcono,
            height: Dimensiones.bloqueIcono,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ColoresApp.fondoSuave,
              borderRadius: BorderRadius.circular(Dimensiones.radioM),
            ),
            child: FaIcon(esMaterial ? IconosApp.material : IconosApp.equipo, color: ColoresApp.secundario),
          ),
          const SizedBox(width: Dimensiones.espacioM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  esMaterial ? TextosApp.tipoMaterial : TextosApp.tipoEquipo,
                  style: textos.labelSmall?.copyWith(color: ColoresApp.secundario, letterSpacing: 1.5),
                ),
                Text(recurso.nombre, style: textos.titleMedium),
                if (recurso.numeroInventario.isNotEmpty)
                  Text(TextosApp.numeroInventario(recurso.numeroInventario), style: secundario),
                if (recurso.caracteristicas.isNotEmpty)
                  Text(
                    recurso.caracteristicas,
                    style: secundario,
                    maxLines: _completa ? null : 2,
                    overflow: _completa ? null : TextOverflow.ellipsis,
                  ),
                if (recurso.porCantidad) Text(TextosApp.disponibles(recurso.libres), style: secundario),
                if (recurso.porCantidad && recurso.porPrioridad > 0)
                  MarcaPrioridad(TextosApp.porPrioridad(recurso.porPrioridad)),
                if (!recurso.porCantidad && recurso.libres == 0 && recurso.porPrioridad > 0)
                  const MarcaPrioridad(TextosApp.porPrioridadEtiqueta),
                // RF-67: alguien apartó unidades de las que ya se habían elegido.
                if (widget.cantidad > recurso.solicitables)
                  Text(
                    TextosApp.pidesYHay(widget.cantidad, recurso.solicitables),
                    style: textos.bodySmall?.copyWith(color: ColoresApp.advertencia),
                  ),
              ],
            ),
          ),
          if (recurso.porCantidad)
            _Cantidad(widget.cantidad, maximo: recurso.solicitables, alCambiar: widget.alCambiar)
          else
            Checkbox(
              value: widget.cantidad > 0,
              onChanged: widget.cantidad == 0 && recurso.solicitables == 0
                  ? null
                  : (marcada) => widget.alCambiar(marcada! ? 1 : 0),
            ),
        ],
      ),
    );
  }
}

class _Cantidad extends StatelessWidget {
  const _Cantidad(this.cantidad, {required this.maximo, required this.alCambiar});

  final int cantidad;
  final int maximo;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: TextosApp.pedirUnaMenos,
            icon: const FaIcon(IconosApp.quitar, size: Dimensiones.iconoS),
            onPressed: cantidad > 0 ? () => alCambiar(cantidad - 1) : null,
          ),
          Text('$cantidad', style: Theme.of(context).textTheme.titleMedium),
          IconButton(
            tooltip: TextosApp.pedirUnaMas,
            icon: const FaIcon(IconosApp.agregar, size: Dimensiones.iconoS),
            onPressed: cantidad < maximo ? () => alCambiar(cantidad + 1) : null,
          ),
        ],
      );
}
