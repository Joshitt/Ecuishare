import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../camara_qr.dart';
import '../qr_vm.dart';
import 'lista_entrega.dart';
import 'visor_qr.dart';

/// Pestaña QR: recibir y devolver el equipo escaneando el código que muestra la web
/// del área (RF-14, RF-19).
class PaginaQr extends StatefulWidget {
  const PaginaQr({super.key, required this.crearCamara, required this.abrirAjustes});

  final CrearCamara crearCamara;
  final Future<void> Function() abrirAjustes;

  @override
  State<PaginaQr> createState() => _PaginaQrState();
}

class _PaginaQrState extends State<PaginaQr> {
  late final AppLifecycleListener _ciclo;
  late final QrVm _vm;
  EstadoQr? _anterior;

  @override
  void initState() {
    super.initState();
    _vm = context.read<QrVm>()..addListener(_alCambiar);
    // RNF-14: al volver a la app se reintenta lo pendiente.
    _ciclo = AppLifecycleListener(onResume: _vm.cargar);
    // Tras el primer dibujo: la VistaModelo avisa cambios y no puede hacerlo mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) => _vm.cargar());
  }

  @override
  void dispose() {
    _vm.removeListener(_alCambiar);
    _ciclo.dispose();
    super.dispose();
  }

  void _alCambiar() {
    final estado = _vm.estado;
    if (estado == _anterior) return;
    _anterior = estado;
    // Movil.txt: vibración breve al reconocer un código bueno.
    if (estado == EstadoQr.revisando) HapticFeedback.mediumImpact();
    if (estado == EstadoQr.sesionVencida) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vm = context.watch<QrVm>();
    // Movil.txt: la cámara solo está activa mientras la pestaña está a la vista.
    final aLaVista = TickerMode.valuesOf(context).enabled;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          children: [
            Text(
              TextosApp.accesoRapido,
              style: textos.labelMedium?.copyWith(color: ColoresApp.secundario, letterSpacing: 1.5),
            ),
            Text(TextosApp.escanearQr, style: textos.headlineLarge),
            const SizedBox(height: Dimensiones.espacioM),
            ...switch (vm.estado) {
              EstadoQr.escaneando || EstadoQr.validando => [
                if (vm.aviso case final aviso?) ...[
                  AvisoLinea(mensaje: aviso),
                  const SizedBox(height: Dimensiones.espacioM),
                ],
                if (aLaVista)
                  VisorQr(
                    // Sin clave, al aparecer el aviso la lista crearía otro visor y otra cámara.
                    key: const ValueKey('visor'),
                    crearCamara: widget.crearCamara,
                    alLeer: vm.leer,
                    alAbrirAjustes: widget.abrirAjustes,
                    consultando: vm.estado == EstadoQr.validando,
                  ),
                const SizedBox(height: Dimensiones.espacioM),
                Text(TextosApp.apuntaAlQr, style: textos.titleMedium, textAlign: TextAlign.center),
                Text(
                  TextosApp.loReconoceremos,
                  style: textos.bodyMedium?.copyWith(color: ColoresApp.textoSecundario),
                  textAlign: TextAlign.center,
                ),
              ],
              // Al reintentar una confirmación guardada ya no hay lista que mostrar.
              EstadoQr.revisando || EstadoQr.enviando when vm.entrega != null => [
                ListaEntrega(
                  entrega: vm.entrega!,
                  enviando: vm.estado == EstadoQr.enviando,
                  alConfirmar: vm.confirmar,
                  alEscanearOtro: vm.escanearOtro,
                ),
              ],
              EstadoQr.confirmada => [
                EstadoVacio(
                  icono: IconosApp.exito,
                  titulo: vm.devolucionRegistrada ? TextosApp.devolucionRegistrada : TextosApp.recepcionRegistrada,
                  mensaje: vm.devolucionRegistrada ? TextosApp.yaNoEnPrestamo : TextosApp.yaEnPrestamo,
                  accion: BotonApp(texto: TextosApp.escanearOtro, alPresionar: vm.escanearOtro),
                ),
              ],
              EstadoQr.pendiente => [
                EstadoVacio(
                  icono: IconosApp.sinConexion,
                  titulo: TextosApp.pendienteDeEnviar,
                  mensaje: vm.sinServicio
                      ? TextosApp.funcionNoDisponible
                      : vm.faltaConfirmar
                      ? TextosApp.confirmacionPendiente
                      : TextosApp.lecturaPendiente,
                  accion: Column(
                    children: [
                      BotonApp(texto: TextosApp.reintentar, alPresionar: vm.reintentar),
                      BotonApp(texto: TextosApp.escanearOtro, tipo: TipoBoton.texto, alPresionar: vm.escanearOtro),
                    ],
                  ),
                ),
              ],
              // Leyendo lo pendiente, reenviándolo o saliendo con la sesión vencida.
              _ => [const Center(child: CircularProgressIndicator())],
            },
          ],
        ),
      ),
    );
  }
}
