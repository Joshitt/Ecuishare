import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/detalle_evento.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../detalle_evento_vm.dart';
import 'etiqueta_estado.dart';
import 'tarjeta_parte.dart';

/// Detalle de un evento propio: sus datos y todo lo que se pidió (RF-43.3).
class PaginaDetalleEvento extends StatefulWidget {
  const PaginaDetalleEvento({super.key});

  @override
  State<PaginaDetalleEvento> createState() => _PaginaDetalleEventoState();
}

class _PaginaDetalleEventoState extends State<PaginaDetalleEvento> {
  @override
  void initState() {
    super.initState();
    // Tras el primer dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final vm = context.read<DetalleEventoVm>();
    await vm.cargar();
    if (mounted && vm.estado == EstadoDetalle.sesionVencida) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DetalleEventoVm>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
          tooltip: TextosApp.volver,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(TextosApp.detalleEvento),
      ),
      body: SafeArea(
        child: switch (vm.estado) {
          EstadoDetalle.listo => _Detalle(vm.detalle!),
          EstadoDetalle.error => _Fallo(TextosApp.errorConexion, alReintentar: _cargar),
          EstadoDetalle.noDisponible => _Fallo(TextosApp.funcionNoDisponible, alReintentar: _cargar),
          // Con la sesión vencida se está saliendo hacia el inicio de sesión.
          EstadoDetalle.cargando || EstadoDetalle.sesionVencida => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle(this.detalle);

  final DetalleEvento detalle;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final evento = detalle.evento;
    final justificacion = detalle.justificacion;
    return ListView(
      padding: const EdgeInsets.all(Dimensiones.espacioL),
      children: [
        Align(alignment: Alignment.centerLeft, child: EtiquetaEstado(evento.estado)),
        const SizedBox(height: Dimensiones.espacioS),
        Text(evento.nombre, style: textos.headlineMedium),
        const SizedBox(height: Dimensiones.espacioM),
        TarjetaApp(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Dato(TextosApp.horarioEvento, TextosApp.horario(evento.inicio, evento.fin)),
              if (evento.lugar.isNotEmpty) _Dato(TextosApp.lugarEvento, evento.lugar),
              _Dato(TextosApp.recogida, TextosApp.fechaHora(detalle.recogida)),
              _Dato(TextosApp.devolucion, TextosApp.fechaHora(evento.devolucion)),
              _Dato(TextosApp.objetivo, detalle.objetivo),
              if (justificacion != null) _Dato(TextosApp.justificacion, justificacion),
            ],
          ),
        ),
        const SizedBox(height: Dimensiones.espacioL),
        Text(TextosApp.loQuePediste, style: textos.titleLarge),
        for (final parte in detalle.partes) ...[
          const SizedBox(height: Dimensiones.espacioM),
          TarjetaParte(parte),
        ],
      ],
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
          Text(valor, style: textos.bodyMedium),
        ],
      ),
    );
  }
}

class _Fallo extends StatelessWidget {
  const _Fallo(this.mensaje, {required this.alReintentar});

  final String mensaje;
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) => EstadoVacio(
        icono: IconosApp.sinConexion,
        titulo: mensaje,
        accion: BotonApp(texto: TextosApp.reintentar, alPresionar: alReintentar),
      );
}
