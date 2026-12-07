import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../solicitud_vm.dart';
import 'buscador_catalogo.dart';
import 'tarjeta_recurso.dart';

/// Catálogo de recursos: el equipo y el material libres para el evento (RF-38, RF-68).
/// Se cierra devolviendo `true` cuando la solicitud quedó enviada.
class PaginaCatalogo extends StatefulWidget {
  const PaginaCatalogo({super.key});

  @override
  State<PaginaCatalogo> createState() => _PaginaCatalogoState();
}

class _PaginaCatalogoState extends State<PaginaCatalogo> {
  @override
  void initState() {
    super.initState();
    // Tras el primer dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final vm = context.read<SolicitudVm>();
    await vm.cargar();
    if (mounted && vm.estadoCatalogo == EstadoCatalogo.sesionVencida) context.go(Rutas.inicio);
  }

  Future<void> _continuar() async {
    // Sin esto, al regresar del resumen se reabre el teclado del buscador.
    FocusManager.instance.primaryFocus?.unfocus();
    final vm = context.read<SolicitudVm>();
    final enviada = await context.push<bool>(Rutas.resumen, extra: vm);
    if (!mounted) return;
    if (enviada == true) {
      context.pop(true);
    } else if (vm.estadoEnvio == EstadoEnvio.rechazado || vm.estadoReparto == EstadoReparto.rechazado) {
      // Si el servidor rechazó, la disponibilidad pudo cambiar.
      await _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vm = context.watch<SolicitudVm>();
    final visibles = vm.recursosVisibles;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
          tooltip: TextosApp.volver,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(TextosApp.nombreApp),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          children: [
            Text(
              TextosApp.todoATuAlcance,
              style: textos.labelMedium?.copyWith(color: ColoresApp.secundario, letterSpacing: 1.5),
            ),
            Text(TextosApp.catalogoRecursos, style: textos.headlineMedium),
            Text(TextosApp.subtituloCatalogo, style: textos.bodyMedium?.copyWith(color: ColoresApp.textoSecundario)),
            const SizedBox(height: Dimensiones.espacioM),
            ...switch (vm.estadoCatalogo) {
              EstadoCatalogo.listo => [
                  const BuscadorCatalogo(),
                  const SizedBox(height: Dimensiones.espacioM),
                  if (vm.seleccionAjustada) ...const [
                    AvisoLinea(mensaje: TextosApp.seleccionAjustada, tipo: TipoAviso.advertencia),
                    SizedBox(height: Dimensiones.espacioM),
                  ],
                  if (vm.recursos.isEmpty)
                    const EstadoVacio(icono: IconosApp.catalogo, titulo: TextosApp.sinRecursos)
                  else if (visibles.isEmpty)
                    const EstadoVacio(icono: IconosApp.buscar, titulo: TextosApp.sinResultados),
                  for (final recurso in visibles) ...[
                    TarjetaRecurso(
                      recurso,
                      key: ValueKey(recurso.clave),
                      cantidad: vm.cantidadDe(recurso),
                      alCambiar: (cantidad) => vm.cambiarCantidad(recurso, cantidad),
                    ),
                    const SizedBox(height: Dimensiones.espacioS),
                  ],
                ],
              EstadoCatalogo.intervaloRechazado => const [
                  EstadoVacio(icono: IconosApp.advertencia, titulo: TextosApp.intervaloRechazado),
                ],
              EstadoCatalogo.error => [_fallo(TextosApp.errorConexion)],
              EstadoCatalogo.noDisponible => [_fallo(TextosApp.funcionNoDisponible)],
              // Con la sesión vencida se está saliendo hacia el inicio de sesión.
              EstadoCatalogo.cargando ||
              EstadoCatalogo.sesionVencida => const [Center(child: CircularProgressIndicator())],
            },
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Dimensiones.espacioM),
          child: BotonApp(
            texto: TextosApp.continuar,
            alPresionar: vm.estadoCatalogo == EstadoCatalogo.listo ? _continuar : null,
          ),
        ),
      ),
    );
  }

  Widget _fallo(String mensaje) => EstadoVacio(
        icono: IconosApp.sinConexion,
        titulo: mensaje,
        accion: BotonApp(texto: TextosApp.reintentar, alPresionar: _cargar),
      );
}
