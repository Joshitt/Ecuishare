import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../datos/modelos/regla_contrasena.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../seguridad_vm.dart';
import 'marco_seccion.dart';

/// Cambio de contraseña (RF-07): pide la actual y cierra las demás sesiones.
class PaginaSeguridad extends StatelessWidget {
  const PaginaSeguridad({super.key});

  Future<void> _enviar(BuildContext context, SeguridadVm vm) async {
    FocusScope.of(context).unfocus();
    await vm.enviar();
    if (vm.sesionVencida && context.mounted) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SeguridadVm>();
    return MarcoSeccion(
      titulo: TextosApp.seguridad,
      child: vm.cambiada
          ? EstadoVacio(
              icono: IconosApp.exito,
              titulo: TextosApp.contrasenaActualizada,
              mensaje: TextosApp.otrasSesionesCerradas,
              accion: BotonApp(texto: TextosApp.volver, alPresionar: () => Navigator.of(context).maybePop()),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Dimensiones.espacioM,
              children: [
                CampoTextoApp(
                  habilitado: !vm.cargando,
                  etiqueta: TextosApp.contrasenaActual,
                  icono: IconosApp.contrasena,
                  esContrasena: true,
                  alCambiar: vm.cambiarActual,
                  error: vm.errorActual,
                ),
                CampoTextoApp(
                  habilitado: !vm.cargando,
                  etiqueta: TextosApp.contrasenaNueva,
                  icono: IconosApp.contrasena,
                  esContrasena: true,
                  maximo: ReglaContrasena.maximo,
                  ayuda: TextosApp.ayudaContrasena,
                  alCambiar: vm.cambiarNueva,
                  error: vm.errorNueva,
                ),
                CampoTextoApp(
                  habilitado: !vm.cargando,
                  etiqueta: TextosApp.confirmarContrasena,
                  icono: IconosApp.contrasena,
                  esContrasena: true,
                  maximo: ReglaContrasena.maximo,
                  alCambiar: vm.cambiarConfirmacion,
                  error: vm.errorConfirmacion,
                ),
                if (vm.mensajeError != null) AvisoLinea(mensaje: vm.mensajeError!),
                BotonApp(
                  texto: TextosApp.cambiarContrasena,
                  cargando: vm.cargando,
                  alPresionar: vm.puedeEnviar ? () => _enviar(context, vm) : null,
                ),
              ],
            ),
    );
  }
}
