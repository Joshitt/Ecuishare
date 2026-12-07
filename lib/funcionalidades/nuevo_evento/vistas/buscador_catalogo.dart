import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../datos/modelos/recurso.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../solicitud_vm.dart';
import 'hoja_filtros.dart';

/// Buscador, botón de filtros y chips por tipo del catálogo (RF-38.4).
class BuscadorCatalogo extends StatefulWidget {
  const BuscadorCatalogo({super.key});

  @override
  State<BuscadorCatalogo> createState() => _BuscadorCatalogoState();
}

class _BuscadorCatalogoState extends State<BuscadorCatalogo> {
  // El campo se vuelve a crear al regresar al catálogo: arranca con lo ya buscado.
  late final _texto = TextEditingController(text: context.read<SolicitudVm>().busqueda);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _abrirFiltros() {
    FocusManager.instance.primaryFocus?.unfocus();
    final vm = context.read<SolicitudVm>();
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => HojaFiltros(vm));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitudVm>();

    Widget chip(String texto, TipoRecurso? tipo) => Padding(
          padding: const EdgeInsets.only(right: Dimensiones.espacioS),
          child: ChoiceChip(
            label: Text(texto),
            selected: vm.tipo == tipo,
            onSelected: (_) => vm.elegirTipo(tipo),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: CampoTextoApp(
                etiqueta: TextosApp.buscarRecursos,
                icono: IconosApp.buscar,
                controlador: _texto,
                accionTeclado: TextInputAction.search,
                alCambiar: vm.buscar,
              ),
            ),
            const SizedBox(width: Dimensiones.espacioS),
            IconButton.outlined(
              tooltip: vm.hayFiltros ? TextosApp.filtrosActivos : TextosApp.filtros,
              constraints: const BoxConstraints.tightFor(
                width: Dimensiones.alturaBotonAmplio,
                height: Dimensiones.alturaBotonAmplio,
              ),
              icon: Badge(
                isLabelVisible: vm.hayFiltros,
                backgroundColor: ColoresApp.acento,
                child: const FaIcon(IconosApp.filtros, size: Dimensiones.iconoM),
              ),
              onPressed: _abrirFiltros,
            ),
          ],
        ),
        const SizedBox(height: Dimensiones.espacioS),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              chip(TextosApp.filtroTodos, null),
              chip(TextosApp.filtroEquipos, TipoRecurso.equipo),
              chip(TextosApp.filtroMaterial, TipoRecurso.material),
            ],
          ),
        ),
        if (vm.hayFiltros)
          TextButton(onPressed: vm.limpiarFiltros, child: const Text(TextosApp.limpiarFiltros)),
      ],
    );
  }
}
