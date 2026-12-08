import 'dart:async';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../mis_eventos_vm.dart';
import 'tarjeta_evento.dart';
import 'tarjeta_sin_eventos.dart';

/// Mis eventos: los próximos y los pasados del solicitante (RF-43 modificado).
class PaginaMisEventos extends StatefulWidget {
  const PaginaMisEventos({super.key, required this.nombre});

  final String nombre;

  @override
  State<PaginaMisEventos> createState() => _PaginaMisEventosState();
}

class _PaginaMisEventosState extends State<PaginaMisEventos> {
  /// El área resuelve desde la web: al volver a la app se piden los estados otra vez.
  late final AppLifecycleListener _alVolver;

  /// Sin notificaciones push todavía: mientras se mira la lista se consulta cada tanto.
  static const _cadaCuanto = Duration(seconds: 10);
  late final Timer _consulta;

  @override
  void initState() {
    super.initState();
    _alVolver = AppLifecycleListener(onResume: _cargar);
    _consulta = Timer.periodic(_cadaCuanto, (_) => _actualizarSiSeVe());
    // Tras el primer dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  @override
  void dispose() {
    _alVolver.dispose();
    _consulta.cancel();
    super.dispose();
  }

  /// No gasta red ni batería con la app en segundo plano, en otra pestaña o tapada por otra pantalla.
  void _actualizarSiSeVe() {
    final enPrimerPlano = (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) == AppLifecycleState.resumed;
    final aLaVista = TickerMode.valuesOf(context).enabled && (ModalRoute.of(context)?.isCurrent ?? true);
    // Solo sobre una lista ya cargada: los fallos tienen su propio "Reintentar".
    if (enPrimerPlano && aLaVista && context.read<MisEventosVm>().estado == EstadoMisEventos.listo) _cargar();
  }

  Future<void> _abrirDetalle(int id) async {
    await context.push(Rutas.detalleDe(id));
    if (mounted) await _cargar();
  }

  Future<void> _cargar() async {
    final vm = context.read<MisEventosVm>();
    await vm.cargar();
    if (mounted && vm.estado == EstadoMisEventos.sesionVencida) context.go(Rutas.inicio);
  }

  Future<void> _anadirEvento() async {
    // El formulario se cierra con `true` cuando la solicitud quedó enviada.
    final enviada = await context.push<bool>(Rutas.nuevoEvento);
    if (enviada != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(TextosApp.solicitudEnviada)));
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vm = context.watch<MisEventosVm>();
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _cargar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensiones.espacioL),
            children: [
              Text(
                TextosApp.saludo(widget.nombre),
                style: textos.labelMedium?.copyWith(color: ColoresApp.secundario, letterSpacing: 1.5),
              ),
              Row(
                children: [
                  Expanded(child: Text(TextosApp.misEventos, style: textos.headlineLarge)),
                  // Sin eventos, el único que crea es el botón de la tarjeta.
                  if (vm.proximos.isNotEmpty || vm.pasados.isNotEmpty)
                    IconButton.filled(
                      tooltip: TextosApp.anadirEvento,
                      style: IconButton.styleFrom(
                        fixedSize: const Size.square(Dimensiones.alturaBoton),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensiones.radioL)),
                      ),
                      icon: const FaIcon(IconosApp.agregar, size: Dimensiones.iconoM),
                      onPressed: _anadirEvento,
                    ),
                ],
              ),
              Text(
                TextosApp.subtituloMisEventos,
                style: textos.bodyMedium?.copyWith(color: ColoresApp.textoSecundario),
              ),
              const SizedBox(height: Dimensiones.espacioM),
              switch (vm.estado) {
                EstadoMisEventos.listo when vm.proximos.isEmpty && vm.pasados.isEmpty =>
                  TarjetaSinEventos(alAnadir: _anadirEvento),
                EstadoMisEventos.listo => _Pestanas(alAbrir: _abrirDetalle, alAnadir: _anadirEvento),
                EstadoMisEventos.error => _Fallo(TextosApp.errorConexion, alReintentar: _cargar),
                EstadoMisEventos.noDisponible => _Fallo(TextosApp.funcionNoDisponible, alReintentar: _cargar),
                // Con la sesión vencida se está saliendo hacia el inicio de sesión.
                EstadoMisEventos.cargando ||
                EstadoMisEventos.sesionVencida => const Center(child: CircularProgressIndicator()),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Pestanas extends StatelessWidget {
  const _Pestanas({required this.alAbrir, required this.alAnadir});

  final ValueChanged<int> alAbrir;
  final VoidCallback alAnadir;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MisEventosVm>();
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final pestana = DefaultTabController.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabBar(
                tabs: [
                  Tab(text: TextosApp.proximos(vm.proximos.length)),
                  const Tab(text: TextosApp.pasados),
                ],
              ),
              const SizedBox(height: Dimensiones.espacioM),
              ListenableBuilder(
                listenable: pestana,
                builder: (context, _) {
                  final enProximos = pestana.index == 0;
                  final eventos = enProximos ? vm.proximos : vm.pasados;
                  if (eventos.isEmpty) {
                    return enProximos
                        ? TarjetaSinEventos(alAnadir: alAnadir)
                        : const EstadoVacio(icono: IconosApp.misEventos, titulo: TextosApp.sinEventosPasados);
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, evento) in eventos.indexed) ...[
                        TarjetaEvento(
                          evento,
                          key: ValueKey(evento.id),
                          destacada: enProximos && i == 0,
                          alTocar: () => alAbrir(evento.id),
                        ),
                        const SizedBox(height: Dimensiones.espacioM),
                      ],
                    ],
                  );
                },
              ),
            ],
          );
        },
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
