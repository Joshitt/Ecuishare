import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/barra_superior.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../datos/modelos/aviso.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../avisos_vm.dart';
import 'tarjeta_aviso.dart';

/// Bandeja de notificaciones, apilada sobre las pantallas principales (Movil.txt, RF-82).
class PaginaNotificaciones extends StatefulWidget {
  const PaginaNotificaciones({super.key});

  @override
  State<PaginaNotificaciones> createState() => _PaginaNotificacionesState();
}

class _PaginaNotificacionesState extends State<PaginaNotificaciones> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final vm = context.read<AvisosVm>();
    await vm.cargar();
    if (mounted && vm.estado == EstadoAvisos.sesionVencida) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vm = context.watch<AvisosVm>();
    return Scaffold(
      appBar: BarraSuperior(
        hayNuevos: vm.sinLeer > 0,
        // Ya se está en la bandeja.
        alTocarCampana: () {},
        alVolver: () => Navigator.of(context).maybePop(),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (aviso) {
          // Antes de tocar fondo, para que la carga no se note.
          if (aviso.metrics.extentAfter < Dimensiones.margenParaCargarMas) vm.cargarMas();
          return false;
        },
        child: ListView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          children: [
            Text(
              TextosApp.sobretituloNotificaciones,
              style: textos.labelMedium?.copyWith(color: ColoresApp.secundario, letterSpacing: 1.5),
            ),
            Text(TextosApp.notificaciones, style: textos.headlineLarge),
            const SizedBox(height: Dimensiones.espacioM),
            ...switch (vm.estado) {
              EstadoAvisos.error => [_fallo(TextosApp.errorConexion)],
              EstadoAvisos.noDisponible => [_fallo(TextosApp.funcionNoDisponible)],
              // Con la sesión vencida se está saliendo hacia el inicio de sesión.
              EstadoAvisos.cargando || EstadoAvisos.sesionVencida => const [Center(child: CircularProgressIndicator())],
              EstadoAvisos.listo => _bandeja(vm, textos),
            },
          ],
        ),
      ),
    );
  }

  Widget _fallo(String mensaje) => EstadoVacio(
    icono: IconosApp.sinConexion,
    titulo: mensaje,
    accion: BotonApp(texto: TextosApp.reintentar, alPresionar: _cargar),
  );

  List<Widget> _bandeja(AvisosVm vm, TextTheme textos) => [
    if (vm.sinLeer > 0)
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Chip(
            label: Text(TextosApp.nuevas(vm.sinLeer)),
            labelStyle: textos.labelMedium?.copyWith(color: ColoresApp.secundario),
            backgroundColor: ColoresApp.fondoSuave,
            side: BorderSide.none,
            shape: const StadiumBorder(),
          ),
          BotonApp(texto: TextosApp.marcarLeidas, tipo: TipoBoton.texto, alPresionar: vm.leerTodos),
        ],
      ),
    if (vm.avisos.isEmpty)
      const EstadoVacio(
        icono: IconosApp.notificaciones,
        titulo: TextosApp.sinAvisosTitulo,
        mensaje: TextosApp.sinAvisosMensaje,
      ),
    ..._porDia(vm, textos),
  ];

  void _abrir(AvisosVm vm, Aviso aviso) {
    unawaited(vm.leer(aviso));
    final evento = aviso.eventoId;
    if (evento != null) context.push(Rutas.detalleDe(evento));
  }

  /// Los avisos ya vienen del más reciente al más antiguo.
  List<Widget> _porDia(AvisosVm vm, TextTheme textos) {
    final lista = <Widget>[];
    String? grupo;
    for (final Aviso aviso in vm.avisos) {
      final dia = TextosApp.diaDeAviso(aviso.fecha, vm.ahora);
      if (dia != grupo) {
        grupo = dia;
        lista.add(
          Padding(
            padding: const EdgeInsets.only(top: Dimensiones.espacioL, bottom: Dimensiones.espacioM),
            child: Text(dia, style: textos.titleMedium),
          ),
        );
      }
      lista.add(
        Padding(
          padding: const EdgeInsets.only(bottom: Dimensiones.espacioM),
          child: TarjetaAviso(aviso, key: ValueKey(aviso.id), ahora: vm.ahora, alTocar: () => _abrir(vm, aviso)),
        ),
      );
    }
    return lista;
  }
}
