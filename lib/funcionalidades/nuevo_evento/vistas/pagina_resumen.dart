import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../solicitud_vm.dart';

/// Lo que se va a pedir, antes de enviarlo a aprobación (RF-59).
class PaginaResumen extends StatelessWidget {
  const PaginaResumen({super.key});

  Future<void> _confirmar(BuildContext context) async {
    final vm = context.read<SolicitudVm>();
    await vm.confirmar();
    if (!context.mounted) return;
    if (vm.estadoEnvio == EstadoEnvio.enviado) context.pop(true);
    if (vm.estadoEnvio == EstadoEnvio.sesionVencida) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vm = context.watch<SolicitudVm>();
    final evento = vm.evento;
    final enviando = vm.estadoEnvio == EstadoEnvio.enviando;
    final aviso = switch (vm.estadoEnvio) {
      EstadoEnvio.rechazado => vm.avisoRechazo,
      EstadoEnvio.error => TextosApp.errorConexion,
      EstadoEnvio.noDisponible => TextosApp.funcionNoDisponible,
      _ => null,
    };

    // Mientras viaja la solicitud no se puede salir: se perdería su respuesta.
    return PopScope(
      canPop: !enviando,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
            tooltip: TextosApp.volver,
            onPressed: () => Navigator.maybePop(context),
          ),
          title: const Text(TextosApp.resumen),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(Dimensiones.espacioL),
            children: [
              TarjetaApp(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Dato(TextosApp.nombreEvento, evento.nombre),
                    _Dato(TextosApp.objetivo, evento.objetivo),
                    _Dato(TextosApp.justificacion, evento.justificacion),
                    _Dato(TextosApp.horarioEvento, TextosApp.horario(evento.inicio!, evento.fin!)),
                    _Dato(TextosApp.recogida, TextosApp.fechaHora(evento.recogida!)),
                    _Dato(TextosApp.devolucion, TextosApp.fechaHora(evento.devolucion!)),
                    _Dato(TextosApp.espacio, evento.espacio!.nombre),
                  ],
                ),
              ),
              const SizedBox(height: Dimensiones.espacioL),
              Text(TextosApp.loQuePediste, style: textos.titleMedium),
              const SizedBox(height: Dimensiones.espacioS),
              if (vm.elegidos.isEmpty) const Text(TextosApp.soloEspacio),
              for (final eleccion in vm.elegidos)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(eleccion.recurso.nombre),
                  subtitle: eleccion.recurso.numeroInventario.isEmpty
                      ? null
                      : Text(TextosApp.numeroInventario(eleccion.recurso.numeroInventario)),
                  trailing: Text(TextosApp.cantidadUnidades(eleccion.cantidad), style: textos.bodyMedium),
                ),
              const SizedBox(height: Dimensiones.espacioL),
              if (aviso != null) ...[
                AvisoLinea(mensaje: aviso),
                const SizedBox(height: Dimensiones.espacioM),
              ],
              BotonApp(
                texto: TextosApp.confirmarSolicitud,
                cargando: enviando,
                alPresionar: () => _confirmar(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensiones.espacioXs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: textos.labelMedium?.copyWith(color: ColoresApp.textoSecundario)),
          Text(valor, style: textos.bodyLarge),
        ],
      ),
    );
  }
}
