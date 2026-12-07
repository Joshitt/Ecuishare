import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../perfil_vm.dart';

/// Perfil. Por ahora solo "Cerrar sesión"; el resto llega en las historias #19 a #21.
class PaginaPerfil extends StatelessWidget {
  const PaginaPerfil({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmado = await showDialog<bool>(context: context, builder: (_) => const _Confirmacion());
    if (confirmado != true || !context.mounted) return;
    await context.read<PerfilVm>().cerrarSesion();
    // `go` reemplaza el historial: "atrás" no regresa a las pantallas con sesión.
    if (context.mounted) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Dimensiones.espacioL),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: BotonApp(
              texto: TextosApp.cerrarSesion,
              icono: IconosApp.cerrarSesion,
              tipo: TipoBoton.peligro,
              cargando: context.watch<PerfilVm>().cargando,
              alPresionar: () => _cerrarSesion(context),
            ),
          ),
        ),
      ),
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
