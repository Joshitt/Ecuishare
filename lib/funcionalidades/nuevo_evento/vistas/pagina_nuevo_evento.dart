import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../datos/modelos/espacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../nuevo_evento_vm.dart';
import '../solicitud_vm.dart';
import 'campo_seleccion.dart';
import 'elegir_fecha_hora.dart';
import 'hoja_espacios.dart';

/// "Añadir evento": los datos del evento, en una sola pantalla (RF-37).
class PaginaNuevoEvento extends StatelessWidget {
  const PaginaNuevoEvento({super.key, this.elegirFecha = elegirFechaHora});

  final SelectorFechaHora elegirFecha;

  Future<void> _elegirEspacio(BuildContext context) async {
    final vm = context.read<NuevoEventoVm>();
    final carga = vm.cargarEspacios();
    final hoja = showModalBottomSheet<Espacio>(context: context, builder: (_) => HojaEspacios(vm));
    await carga;
    if (context.mounted && vm.estadoEspacios == EstadoEspacios.sesionVencida) {
      context.go(Rutas.inicio);
      return;
    }
    final elegido = await hoja;
    if (elegido != null) vm.elegirEspacio(elegido);
  }

  Future<void> _continuar(BuildContext context) async {
    if (!context.read<NuevoEventoVm>().comprobar()) return;
    final enviada = await context.push<bool>(Rutas.catalogo, extra: context.read<SolicitudVm>());
    if (enviada == true && context.mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NuevoEventoVm>();

    Widget fecha(String etiqueta, DateTime? valor, ValueChanged<DateTime> alElegir, String? error) => CampoSeleccion(
          etiqueta: etiqueta,
          icono: IconosApp.horario,
          valor: valor == null ? null : TextosApp.fechaHora(valor),
          error: error,
          alTocar: () async {
            final elegida = await elegirFecha(context, valor);
            if (elegida != null) alElegir(elegida);
          },
        );

    const separacion = SizedBox(height: Dimensiones.espacioM);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
          tooltip: TextosApp.volver,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(TextosApp.anadirEvento),
      ),
      body: SafeArea(
        // Sin lista perezosa: un campo fuera de la vista no debe perder lo escrito.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Los máximos son los del servidor.
              CampoTextoApp(
                etiqueta: TextosApp.nombreEvento,
                maximo: 150,
                capitalizacion: TextCapitalization.sentences,
                alCambiar: vm.cambiarNombre,
              ),
              separacion,
              CampoTextoApp(
                etiqueta: TextosApp.objetivo,
                maximo: 500,
                capitalizacion: TextCapitalization.sentences,
                alCambiar: vm.cambiarObjetivo,
              ),
              separacion,
              CampoTextoApp(
                etiqueta: TextosApp.justificacion,
                capitalizacion: TextCapitalization.sentences,
                alCambiar: vm.cambiarJustificacion,
              ),
              separacion,
              fecha(TextosApp.inicioEvento, vm.inicio, vm.cambiarInicio,
                  vm.inicioNoFuturo ? TextosApp.errorInicio : null),
              separacion,
              fecha(TextosApp.finEvento, vm.fin, vm.cambiarFin, vm.finNoPosterior ? TextosApp.errorFin : null),
              separacion,
              fecha(TextosApp.recogida, vm.recogida, vm.cambiarRecogida,
                  vm.recogidaTardia ? TextosApp.errorRecogida : null),
              separacion,
              fecha(TextosApp.devolucion, vm.devolucion, vm.cambiarDevolucion,
                  vm.devolucionTemprana ? TextosApp.errorDevolucion : null),
              separacion,
              CampoSeleccion(
                etiqueta: TextosApp.espacio,
                icono: IconosApp.lugar,
                valor: vm.espacio?.nombre,
                ayuda: vm.puedeElegirEspacio ? null : TextosApp.primeroFechas,
                alTocar: vm.puedeElegirEspacio ? () => _elegirEspacio(context) : null,
              ),
              const SizedBox(height: Dimensiones.espacioL),
              BotonApp(
                texto: TextosApp.continuar,
                alPresionar: vm.puedeContinuar ? () => _continuar(context) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
