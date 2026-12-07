import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../cancelacion_vm.dart';

/// Pide el motivo y la confirmación de una cancelación (RF-84). Solo se cierra con
/// "Volver" o al terminar, y no mientras envía.
Future<void> mostrarHojaCancelacion(BuildContext context, CancelacionVm vm) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => _HojaCancelacion(vm),
    );

class _HojaCancelacion extends StatelessWidget {
  const _HojaCancelacion(this.vm);

  /// El servidor admite hasta 500 caracteres de motivo.
  static const _maximoMotivo = 500;

  final CancelacionVm vm;

  Future<void> _confirmar(BuildContext context) async {
    await vm.confirmar();
    final termino = vm.estado == EstadoCancelacion.enviada || vm.estado == EstadoCancelacion.sesionVencida;
    if (termino && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final articulo = vm.articulo;
    return Padding(
      // Para que el teclado no tape el motivo ni los botones.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final enviando = vm.estado == EstadoCancelacion.enviando;
              final fallo = switch (vm.estado) {
                EstadoCancelacion.rechazada => vm.aviso,
                EstadoCancelacion.error => TextosApp.errorConexion,
                EstadoCancelacion.noDisponible => TextosApp.funcionNoDisponible,
                _ => null,
              };
              return PopScope(
                canPop: !enviando,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      articulo == null ? TextosApp.cancelarEvento : TextosApp.cancelarDe(articulo.nombre),
                      style: textos.titleLarge,
                    ),
                    if (articulo != null && articulo.unidades > 1)
                      _Cantidad(vm.cantidad, maximo: articulo.unidades, alCambiar: enviando ? null : vm.elegirCantidad),
                    if (articulo != null && vm.esTotal) ...[
                      const SizedBox(height: Dimensiones.espacioM),
                      const AvisoLinea(mensaje: TextosApp.avisoCancelaTodo, tipo: TipoAviso.advertencia),
                    ],
                    const SizedBox(height: Dimensiones.espacioM),
                    CampoTextoApp(
                      // Los avisos aparecen y desaparecen arriba: la clave conserva lo escrito.
                      key: const ValueKey('motivo'),
                      etiqueta: TextosApp.motivoCancelacion,
                      maximo: _maximoMotivo,
                      capitalizacion: TextCapitalization.sentences,
                      habilitado: !enviando,
                      alCambiar: vm.escribirMotivo,
                    ),
                    if (vm.dejaFalta) ...[
                      const SizedBox(height: Dimensiones.espacioM),
                      const AvisoLinea(mensaje: TextosApp.avisoFalta, tipo: TipoAviso.advertencia),
                    ],
                    if (fallo != null) ...[
                      const SizedBox(height: Dimensiones.espacioM),
                      AvisoLinea(mensaje: fallo),
                    ],
                    const SizedBox(height: Dimensiones.espacioL),
                    BotonApp(
                      texto: TextosApp.botonConfirmarCancelacion,
                      tipo: TipoBoton.peligro,
                      cargando: enviando,
                      alPresionar: vm.puedeConfirmar ? () => _confirmar(context) : null,
                    ),
                    BotonApp(
                      texto: TextosApp.volver,
                      tipo: TipoBoton.texto,
                      alPresionar: enviando ? null : () => Navigator.pop(context),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Cantidad extends StatelessWidget {
  const _Cantidad(this.cantidad, {required this.maximo, required this.alCambiar});

  final int cantidad;
  final int maximo;

  /// Nulo mientras se envía.
  final ValueChanged<int>? alCambiar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cambiar = alCambiar;
    return Row(
      children: [
        Expanded(child: Text(TextosApp.unidadesACancelar, style: textos.bodyLarge)),
        IconButton(
          tooltip: TextosApp.cancelarUnaMenos,
          icon: const FaIcon(IconosApp.quitar, size: Dimensiones.iconoS),
          onPressed: cambiar != null && cantidad > 1 ? () => cambiar(cantidad - 1) : null,
        ),
        Text('$cantidad', style: textos.titleMedium),
        IconButton(
          tooltip: TextosApp.cancelarUnaMas,
          icon: const FaIcon(IconosApp.agregar, size: Dimensiones.iconoS),
          onPressed: cambiar != null && cantidad < maximo ? () => cambiar(cantidad + 1) : null,
        ),
      ],
    );
  }
}
