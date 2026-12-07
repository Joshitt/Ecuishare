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
import '../crear_cuenta_vm.dart';

/// Pantalla "Crear cuenta" (RF-56).
class PaginaCrearCuenta extends StatelessWidget {
  const PaginaCrearCuenta({super.key});

  // Esta pantalla se abre encima del inicio de sesión: volver conserva el correo escrito allí.
  void _volverAlInicio(BuildContext context) => context.pop();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrearCuentaVm>();
    if (vm.creada) {
      return Scaffold(
        body: SafeArea(
          child: EstadoVacio(
            icono: IconosApp.correo,
            titulo: TextosApp.cuentaCreada,
            accion: BotonApp(texto: TextosApp.iniciarSesion, alPresionar: () => _volverAlInicio(context)),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        // Con scroll para que el teclado no tape los campos ni el botón.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Dimensiones.espacioM,
            children: [
              _Encabezado(alVolver: () => _volverAlInicio(context)),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.nombre,
                sugerencia: TextosApp.sugerenciaNombre,
                capitalizacion: TextCapitalization.words,
                icono: IconosApp.perfil,
                alCambiar: vm.cambiarNombre,
                alSalir: () => vm.salirDe(CampoRegistro.nombre),
                error: vm.errorDe(CampoRegistro.nombre),
              ),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.apellidos,
                sugerencia: TextosApp.sugerenciaApellidos,
                capitalizacion: TextCapitalization.words,
                icono: IconosApp.perfil,
                alCambiar: vm.cambiarApellidos,
                alSalir: () => vm.salirDe(CampoRegistro.apellidos),
                error: vm.errorDe(CampoRegistro.apellidos),
              ),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.correo,
                sugerencia: TextosApp.sugerenciaCorreo,
                icono: IconosApp.correo,
                teclado: TextInputType.emailAddress,
                alCambiar: vm.cambiarCorreo,
                alSalir: () => vm.salirDe(CampoRegistro.correo),
                error: vm.errorDe(CampoRegistro.correo),
              ),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.telefonoOpcional,
                icono: IconosApp.telefono,
                teclado: TextInputType.phone,
                alCambiar: vm.cambiarTelefono,
              ),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.contrasena,
                sugerencia: TextosApp.sugerenciaContrasena,
                icono: IconosApp.contrasena,
                esContrasena: true,
                maximo: CrearCuentaVm.maximoContrasena,
                ayuda: TextosApp.ayudaContrasena,
                alCambiar: vm.cambiarContrasena,
                alSalir: () => vm.salirDe(CampoRegistro.contrasena),
                error: vm.errorDe(CampoRegistro.contrasena),
              ),
              CampoTextoApp(
                habilitado: !vm.cargando,
                etiqueta: TextosApp.confirmarContrasena,
                sugerencia: TextosApp.sugerenciaConfirmacion,
                icono: IconosApp.contrasena,
                esContrasena: true,
                maximo: CrearCuentaVm.maximoContrasena,
                alCambiar: vm.cambiarConfirmacion,
                error: vm.errorDe(CampoRegistro.confirmacion),
              ),
              CheckboxListTile(
                value: vm.aceptaTerminos,
                onChanged: vm.cargando ? null : (valor) => vm.aceptarTerminos(valor ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(TextosApp.aceptoTerminos, style: Theme.of(context).textTheme.bodySmall),
              ),
              if (vm.aviso != null) AvisoLinea(mensaje: vm.aviso!),
              BotonApp(
                texto: TextosApp.crearCuenta,
                cargando: vm.cargando,
                alPresionar: vm.puedeEnviar ? vm.enviar : null,
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(TextosApp.yaTienesCuenta, style: Theme.of(context).textTheme.bodySmall),
                  BotonApp(
                    texto: TextosApp.iniciarSesion,
                    tipo: TipoBoton.texto,
                    alPresionar: () => _volverAlInicio(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flecha de regreso, logotipo y título del formulario (Movil.txt).
class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.alVolver});

  final VoidCallback alVolver;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton.outlined(
          onPressed: alVolver,
          tooltip: TextosApp.volver,
          icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
        ),
        const SizedBox(height: Dimensiones.espacioM),
        Text(TextosApp.nombreApp, style: textos.headlineSmall?.copyWith(color: colores.primary)),
        Text(TextosApp.lema, style: textos.labelMedium?.copyWith(color: colores.onSurfaceVariant)),
        const SizedBox(height: Dimensiones.espacioL),
        Text(TextosApp.nuevaCuenta, style: textos.labelMedium?.copyWith(color: colores.secondary)),
        Text(TextosApp.creaTuCuenta, style: textos.headlineSmall),
        const SizedBox(height: Dimensiones.espacioXs),
        Text(TextosApp.subtituloRegistro, style: textos.bodyMedium?.copyWith(color: colores.onSurfaceVariant)),
      ],
    );
  }
}
