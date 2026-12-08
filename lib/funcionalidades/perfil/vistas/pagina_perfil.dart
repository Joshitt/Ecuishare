import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/contador_avisos_vm.dart';
import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../perfil_vm.dart';
import 'lista_opciones.dart';
import 'tarjeta_cuenta.dart';

/// Perfil: la cuenta, el menú de opciones y "Cerrar sesión" (Movil.txt, "Perfil").
class PaginaPerfil extends StatefulWidget {
  const PaginaPerfil({super.key});

  @override
  State<PaginaPerfil> createState() => _PaginaPerfilState();
}

class _PaginaPerfilState extends State<PaginaPerfil> {
  bool _aLaVista = false;

  /// Las pestañas conservan su estado: los conteos se piden cada vez que Perfil vuelve a verse.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final aLaVista = TickerMode.valuesOf(context).enabled;
    // Tras el dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    if (aLaVista && !_aLaVista) WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
    _aLaVista = aLaVista;
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    final vm = context.read<PerfilVm>();
    await vm.cargar();
    if (mounted && vm.sesionVencida) context.go(Rutas.inicio);
  }

  Future<void> _abrirBandeja() async {
    await context.push(Rutas.notificaciones);
    // Pudo leer avisos: se actualizan la campana y los conteos de aquí.
    if (!mounted) return;
    unawaited(context.read<ContadorAvisosVm>().cargar());
    await _cargar();
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmado = await showDialog<bool>(context: context, builder: (_) => const _Confirmacion());
    if (confirmado != true || !context.mounted) return;
    await context.read<PerfilVm>().cerrarSesion();
    // `go` reemplaza el historial: "atrás" no regresa a las pantallas con sesión.
    if (context.mounted) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PerfilVm>();
    final cuenta = vm.perfil;
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensiones.espacioL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Dimensiones.espacioL,
          children: [
            const _Encabezado(),
            if (cuenta != null)
              TarjetaCuenta(perfil: cuenta, eventosProximos: vm.eventosProximos, avisosNuevos: vm.avisosSinLeer)
            else if (vm.mensajeFallo != null) ...[
              AvisoLinea(mensaje: vm.mensajeFallo!),
              BotonApp(texto: TextosApp.reintentar, tipo: TipoBoton.texto, alPresionar: _cargar),
            ],
            ListaOpciones(avisosNuevos: vm.avisosSinLeer, alAbrirNotificaciones: _abrirBandeja),
            BotonApp(
              texto: TextosApp.cerrarSesion,
              icono: IconosApp.cerrarSesion,
              tipo: TipoBoton.peligro,
              cargando: vm.cargando,
              alPresionar: () => _cerrarSesion(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TextosApp.tuCuenta,
          style: textos.labelMedium?.copyWith(color: colores.secondary, fontWeight: FontWeight.w600, letterSpacing: 1.5),
        ),
        Text(TextosApp.perfil, style: textos.headlineLarge),
        Text(TextosApp.subtituloPerfil, style: textos.bodyMedium?.copyWith(color: colores.onSurfaceVariant)),
      ],
    );
  }
}

class _Confirmacion extends StatelessWidget {
  const _Confirmacion();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: const Text(TextosApp.confirmarCierreSesion),
      actions: [
        BotonApp(
          texto: TextosApp.cancelar,
          tipo: TipoBoton.texto,
          alPresionar: () => Navigator.of(context).pop(false),
        ),
        BotonApp(
          texto: TextosApp.cerrarSesion,
          tipo: TipoBoton.texto,
          alPresionar: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
