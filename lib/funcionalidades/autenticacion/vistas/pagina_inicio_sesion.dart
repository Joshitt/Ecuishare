import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
        // Con scroll para que el teclado no tape los campos ni el botón (Movil.txt).
        child: LayoutBuilder(
          builder: (context, espacio) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: espacio.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Dimensiones.anchoMaximo),
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensiones.margenAcceso),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Encabezado(),
                        const SizedBox(height: Dimensiones.espacioL),
                        CampoTextoApp(
                          habilitado: !vm.cargando,
                          // Al enfocar un campo se desplaza hasta dejar ver también el botón.
                          margenInferiorVisible: Dimensiones.visibleBajoCampo,
                          etiqueta: TextosApp.correoElectronico,
                          etiquetaArriba: true,
                          sugerencia: TextosApp.sugerenciaCorreo,
                          icono: IconosApp.correo,
                          teclado: TextInputType.emailAddress,
                          alCambiar: vm.cambiarCorreo,
                          alSalir: vm.salirDelCorreo,
                          error: vm.errorCorreo,
                          marcarError: vm.credencialesRechazadas,
                        ),
                        const SizedBox(height: Dimensiones.espacioM),
                        CampoTextoApp(
                          habilitado: !vm.cargando,
                          // Al enfocar un campo se desplaza hasta dejar ver también el botón.
                          margenInferiorVisible: Dimensiones.visibleBajoCampo,
                          etiqueta: TextosApp.contrasena,
                          etiquetaArriba: true,
                          sugerencia: TextosApp.sugerenciaContrasenaInicio,
                          icono: IconosApp.contrasena,
                          esContrasena: true,
                          alCambiar: vm.cambiarContrasena,
                          error: vm.credencialesRechazadas ? vm.mensajeError : null,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: BotonApp(
                            texto: TextosApp.olvidasteContrasena,
                            tipo: TipoBoton.texto,
                            alPresionar: () => context.push(Rutas.restablecerContrasena),
                          ),
                        ),
                        if (vm.mensajeError != null && !vm.credencialesRechazadas) ...[
                          const SizedBox(height: Dimensiones.espacioM),
                          AvisoLinea(mensaje: vm.mensajeError!),
                        ],
                        const SizedBox(height: Dimensiones.espacioL),
                        BotonApp(
                          texto: TextosApp.iniciarSesion,
                          tipo: TipoBoton.acceso,
                          cargando: vm.cargando,
                          alPresionar: vm.puedeEnviar ? () => _enviar(context, vm) : null,
                        ),
                        const SizedBox(height: Dimensiones.espacioS),
                        // `push` y no `go`: al volver se conserva lo escrito aquí (RF-56).
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(TextosApp.noTienesCuenta, style: Theme.of(context).textTheme.bodySmall),
                            BotonApp(
                              texto: TextosApp.crearCuenta,
                              tipo: TipoBoton.texto,
                              alPresionar: () => context.push(Rutas.crearCuenta),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Marca, tarjeta de bienvenida y título del formulario (Movil.txt).
class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: Dimensiones.espacioS,
          children: [
            Container(
              width: Dimensiones.cuadroMarca,
              height: Dimensiones.cuadroMarca,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colores.primary,
                borderRadius: BorderRadius.circular(Dimensiones.radioM),
              ),
              child: FaIcon(IconosApp.marca, size: Dimensiones.iconoL, color: colores.onPrimary),
            ),
            // Con letra del sistema muy grande, el nombre se encoge en vez de desbordar.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(TextosApp.nombreApp, style: textos.displaySmall),
              ),
            ),
          ],
        ),
        const SizedBox(height: Dimensiones.espacioXs),
        Text(
          TextosApp.lema,
          style: textos.labelMedium?.copyWith(
            color: colores.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: Dimensiones.espacioL),
        Container(
          padding: const EdgeInsets.all(Dimensiones.margenAcceso),
          decoration: BoxDecoration(
            color: colores.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(Dimensiones.radioXl),
          ),
          child: Text(TextosApp.bienvenida, style: textos.headlineSmall?.copyWith(color: colores.secondary)),
        ),
        const SizedBox(height: Dimensiones.espacioL),
        Text(TextosApp.holaDeNuevo, style: textos.headlineLarge),
        const SizedBox(height: Dimensiones.espacioXs),
        Text(TextosApp.subtituloInicio, style: textos.bodyMedium?.copyWith(color: colores.onSurfaceVariant)),
      ],
    );
  }
}
