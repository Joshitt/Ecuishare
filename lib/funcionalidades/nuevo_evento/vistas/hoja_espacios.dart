import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../compartido/widgets/foto_articulo.dart';
import '../../../datos/modelos/espacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/textos.dart';
import '../nuevo_evento_vm.dart';
import 'marca_prioridad.dart';

/// Abre la hoja de espacios y deja elegido el que se toque. Devuelve si se eligió uno.
Future<bool> elegirEspacio(BuildContext context, NuevoEventoVm vm) async {
  final carga = vm.cargarEspacios();
  final hoja = showModalBottomSheet<Espacio>(context: context, builder: (_) => HojaEspacios(vm));
  await carga;
  if (context.mounted && vm.estadoEspacios == EstadoEspacios.sesionVencida) {
    context.go(Rutas.inicio);
    return false;
  }
  final elegido = await hoja;
  if (elegido != null) vm.elegirEspacio(elegido);
  return elegido != null;
}

/// Hoja inferior con los espacios disponibles. Al tocar uno se cierra y lo devuelve.
class HojaEspacios extends StatelessWidget {
  const HojaEspacios(this.vm, {super.key});

  final NuevoEventoVm vm;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => switch (vm.estadoEspacios) {
        EstadoEspacios.listo when vm.espacios.isEmpty =>
          const EstadoVacio(icono: IconosApp.lugar, titulo: TextosApp.sinEspacios),
        EstadoEspacios.listo => ListView(
            shrinkWrap: true,
            children: [
              for (final espacio in vm.espacios)
                ListTile(
                  leading: FotoArticulo(url: espacio.fotoUrl, icono: IconosApp.lugar, cargar: vm.foto),
                  title: Text(espacio.nombre),
                  subtitle: _detalle(espacio),
                  onTap: () => Navigator.pop(context, espacio),
                ),
            ],
          ),
        EstadoEspacios.intervaloRechazado =>
          const EstadoVacio(icono: IconosApp.advertencia, titulo: TextosApp.intervaloRechazado),
        EstadoEspacios.error => _fallo(TextosApp.errorConexion),
        EstadoEspacios.noDisponible => _fallo(TextosApp.funcionNoDisponible),
        // Con la sesión vencida se está saliendo hacia el inicio de sesión.
        EstadoEspacios.cargando ||
        EstadoEspacios.sesionVencida => const Center(heightFactor: 4, child: CircularProgressIndicator()),
      },
    );
  }

  /// El área y, si no está libre, la marca de prioridad (RF-92).
  Widget? _detalle(Espacio espacio) {
    if (espacio.area.isEmpty && !espacio.porPrioridad) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (espacio.area.isNotEmpty) Text(espacio.area),
        if (espacio.porPrioridad) const MarcaPrioridad(TextosApp.porPrioridadEtiqueta),
      ],
    );
  }

  Widget _fallo(String mensaje) => EstadoVacio(
        icono: IconosApp.sinConexion,
        titulo: mensaje,
        accion: BotonApp(texto: TextosApp.reintentar, alPresionar: vm.cargarEspacios),
      );
}
