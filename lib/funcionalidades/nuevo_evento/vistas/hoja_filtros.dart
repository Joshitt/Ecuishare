import 'package:flutter/material.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../solicitud_vm.dart';

/// Hoja inferior para elegir un área y una categoría (RF-38.4). Se aplican al elegirlas.
class HojaFiltros extends StatelessWidget {
  const HojaFiltros(this.vm, {super.key});

  final SolicitudVm vm;

  @override
  Widget build(BuildContext context) {
    Widget lista(String etiqueta, String todas, Map<int, String> opciones, int? valor, ValueChanged<int?> alElegir) =>
        DropdownButtonFormField<int?>(
          initialValue: valor,
          isExpanded: true,
          decoration: InputDecoration(labelText: etiqueta),
          items: [
            DropdownMenuItem(value: null, child: Text(todas)),
            for (final MapEntry(key: id, value: nombre) in opciones.entries)
              DropdownMenuItem(value: id, child: Text(nombre, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: alElegir,
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensiones.espacioL),
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              lista(TextosApp.filtroArea, TextosApp.todasLasAreas, vm.areas, vm.areaId, vm.filtrarPorArea),
              const SizedBox(height: Dimensiones.espacioM),
              lista(TextosApp.filtroCategoria, TextosApp.todasLasCategorias, vm.categorias, vm.categoriaId,
                  vm.filtrarPorCategoria),
              const SizedBox(height: Dimensiones.espacioL),
              BotonApp(texto: TextosApp.aceptar, alPresionar: () => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}
