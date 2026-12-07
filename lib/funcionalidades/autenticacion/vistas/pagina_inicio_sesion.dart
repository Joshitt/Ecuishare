import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../inicio_sesion_vm.dart';

/// Pantalla de inicio de sesión (RF-01).
class PaginaInicioSesion extends StatelessWidget {
  const PaginaInicioSesion({super.key});

  Future<void> _enviar(BuildContext context, InicioSesionVm vm) async {
    await vm.enviar();
    final sesion = vm.sesion;
    if (sesion != null && context.mounted) {
      // El nombre viaja con la navegación; cuando exista la sesión persistente (#2) vendrá de ahí.
      context.go(Rutas.misEventos, extra: sesion.nombre);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InicioSesionVm>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Dimensiones.anchoMaximo),
            child: Padding(
              padding: const EdgeInsets.all(Dimensiones.espacioL),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CampoTextoApp(
                    etiqueta: TextosApp.correo,
                    icono: IconosApp.correo,
                    teclado: TextInputType.emailAddress,
                    alCambiar: vm.cambiarCorreo,
                  ),
                  const SizedBox(height: Dimensiones.espacioM),
                  CampoTextoApp(
                    etiqueta: TextosApp.contrasena,
                    icono: IconosApp.contrasena,
                    esContrasena: true,
                    alCambiar: vm.cambiarContrasena,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: BotonApp(
                      texto: TextosApp.olvidasteContrasena,
                      tipo: TipoBoton.texto,
                      alPresionar: () => context.push(Rutas.restablecerContrasena),
                    ),
                  ),
                  if (vm.mensajeError != null) ...[
                    const SizedBox(height: Dimensiones.espacioM),
                    AvisoLinea(mensaje: vm.mensajeError!),
                  ],
                  const SizedBox(height: Dimensiones.espacioL),
                  BotonApp(
                    texto: TextosApp.iniciarSesion,
                    alPresionar: vm.puedeEnviar ? () => _enviar(context, vm) : null,
                  ),
                  const SizedBox(height: Dimensiones.espacioS),
                  // `push` y no `go`: al volver se conserva lo escrito aquí (RF-56).
                  BotonApp(
                    texto: TextosApp.crearCuenta,
                    tipo: TipoBoton.texto,
                    alPresionar: () => context.push(Rutas.crearCuenta),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
