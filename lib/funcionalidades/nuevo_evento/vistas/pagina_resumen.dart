import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/area_asignada.dart';
import '../../../datos/modelos/nueva_solicitud.dart';
import '../../../datos/modelos/recurso.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../solicitud_vm.dart';
import 'hoja_espacios.dart';

/// Lo que se va a pedir, antes de enviarlo a aprobación (RF-59).
class PaginaResumen extends StatefulWidget {
  const PaginaResumen({super.key});

  @override
  State<PaginaResumen> createState() => _PaginaResumenState();
}

class _PaginaResumenState extends State<PaginaResumen> {
  @override
  void initState() {
    super.initState();
    // Tras el primer dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargarReparto());
  }

  Future<void> _cargarReparto() async {
    final vm = context.read<SolicitudVm>();
    await vm.cargarReparto();
    if (mounted && vm.estadoReparto == EstadoReparto.sesionVencida) context.go(Rutas.inicio);
  }

  Future<void> _confirmar() async {
    final vm = context.read<SolicitudVm>();
    // RF-64: quitarle unidades a alguien no se puede deshacer; se pregunta antes de enviar.
    if (vm.quitaUnidades) {
      final aceptado = await showDialog<bool>(
        context: context,
        builder: (_) => const _Pregunta(TextosApp.avisoPrioridad, TextosApp.confirmarSolicitud),
      );
      if (aceptado != true || !mounted) return;
    }
    await vm.confirmar();
    if (!mounted) return;
    if (vm.estadoEnvio == EstadoEnvio.enviado) context.pop(true);
    if (vm.estadoEnvio == EstadoEnvio.sesionVencida || vm.estadoReparto == EstadoReparto.sesionVencida) {
      context.go(Rutas.inicio);
    }
  }

  /// No se envía nada: al cerrarse las pantallas del evento se pierde lo capturado (RF-67).
  Future<void> _cancelar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => const _Pregunta(TextosApp.confirmarCancelacion, TextosApp.cancelarSolicitud),
    );
    if (confirmado == true && mounted) context.pop(false);
  }

  Future<void> _cambiarEspacio() async {
    final vm = context.read<SolicitudVm>();
    if (!await elegirEspacio(context, vm.evento) || !mounted) return;
    await vm.revisarEspacio();
    if (mounted && vm.estadoReparto == EstadoReparto.sesionVencida) context.go(Rutas.inicio);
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
    final hayRecursos = vm.elegidos.isNotEmpty;
    final sinEspacio = vm.estadoReparto == EstadoReparto.espacioNoDisponible;
    final falloReparto = switch (vm.estadoReparto) {
      EstadoReparto.espacioNoDisponible => TextosApp.espacioNoDisponible,
      EstadoReparto.rechazado => vm.avisoReparto,
      EstadoReparto.error => TextosApp.errorConexion,
      EstadoReparto.noDisponible => TextosApp.funcionNoDisponible,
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
              if (!hayRecursos) const Text(TextosApp.soloEspacio),
              for (final eleccion in vm.elegidos)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(eleccion.recurso.nombre),
                  subtitle: _detalle(eleccion.recurso, vm.procedenciaDe(eleccion.recurso)),
                  trailing: Text(TextosApp.cantidadUnidades(eleccion.cantidad), style: textos.bodyMedium),
                ),
              if (vm.estadoReparto == EstadoReparto.cargando)
                const Center(child: CircularProgressIndicator()),
              if (hayRecursos && vm.estadoReparto == EstadoReparto.listo)
                const AvisoLinea(mensaje: TextosApp.repartoPuedeCambiar, tipo: TipoAviso.advertencia),
              for (final Eleccion(:recurso, :cantidad) in vm.elegidos)
                if (vm.hayFaltante && vm.cubiertoDe(recurso) < cantidad) ...[
                  const SizedBox(height: Dimensiones.espacioS),
                  AvisoLinea(
                    mensaje: TextosApp.cubierto(recurso.nombre, vm.cubiertoDe(recurso), cantidad),
                    tipo: TipoAviso.advertencia,
                  ),
                ],
              if (falloReparto != null) ...[
                AvisoLinea(mensaje: falloReparto),
                BotonApp(
                  texto: sinEspacio ? TextosApp.elegirOtroEspacio : TextosApp.reintentar,
                  tipo: TipoBoton.texto,
                  alPresionar: sinEspacio ? _cambiarEspacio : _cargarReparto,
                ),
              ],
              const SizedBox(height: Dimensiones.espacioL),
              if (aviso != null) ...[
                AvisoLinea(mensaje: aviso),
                const SizedBox(height: Dimensiones.espacioM),
              ],
              BotonApp(
                texto: vm.hayFaltante ? TextosApp.continuarConDisponible : TextosApp.confirmarSolicitud,
                cargando: enviando,
                alPresionar: vm.puedeConfirmar ? _confirmar : null,
              ),
              if (vm.hayFaltante) ...[
                const SizedBox(height: Dimensiones.espacioS),
                BotonApp(
                  texto: TextosApp.cancelarSolicitud,
                  tipo: TipoBoton.secundario,
                  alPresionar: enviando ? null : _cancelar,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Se cierra con `true` si se elige la acción y con `false` al volver.
class _Pregunta extends StatelessWidget {
  const _Pregunta(this.mensaje, this.accion);

  final String mensaje;
  final String accion;

  @override
  Widget build(BuildContext context) => AlertDialog(
        content: Text(mensaje),
        actions: [
          BotonApp(
            texto: TextosApp.volver,
            tipo: TipoBoton.texto,
            alPresionar: () => Navigator.of(context).pop(false),
          ),
          BotonApp(texto: accion, tipo: TipoBoton.texto, alPresionar: () => Navigator.of(context).pop(true)),
        ],
      );
}

/// El inventario de la unidad y de qué área o áreas viene (RF-39).
Widget? _detalle(Recurso recurso, List<AreaAsignada> areas) {
  final lineas = [
    if (recurso.numeroInventario.isNotEmpty) TextosApp.numeroInventario(recurso.numeroInventario),
    for (final area in areas) TextosApp.procedencia(area.nombre, areas.length > 1 ? area.cantidad : null),
  ];
  if (lineas.isEmpty) return null;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [for (final linea in lineas) Text(linea)],
  );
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
