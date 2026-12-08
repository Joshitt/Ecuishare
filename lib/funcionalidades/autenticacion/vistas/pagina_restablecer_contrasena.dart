import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../restablecer_contrasena_vm.dart';

/// Pantalla "Restablecer contraseña" (RF-05).
class PaginaRestablecerContrasena extends StatelessWidget {
  const PaginaRestablecerContrasena({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RestablecerContrasenaVm>();
    if (vm.enviado) {
      return Scaffold(
        body: SafeArea(
          child: EstadoVacio(
            icono: IconosApp.correo,
            titulo: TextosApp.enlaceEnviado,
            accion: BotonApp(texto: TextosApp.iniciarSesion, alPresionar: () => context.pop()),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Dimensiones.espacioM,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.outlined(
                  onPressed: () => context.pop(),
                  tooltip: TextosApp.volver,
                  icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
                ),
              ),
              Text(TextosApp.restablecerContrasena, style: Theme.of(context).textTheme.headlineSmall),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.correo,
                sugerencia: TextosApp.sugerenciaCorreo,
                icono: IconosApp.correo,
                teclado: TextInputType.emailAddress,
                alCambiar: vm.cambiarCorreo,
              ),
              if (vm.aviso != null) AvisoLinea(mensaje: vm.aviso!),
              BotonApp(
                texto: TextosApp.enviarEnlace,
                cargando: vm.cargando,
                alPresionar: vm.puedeEnviar ? vm.enviar : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
