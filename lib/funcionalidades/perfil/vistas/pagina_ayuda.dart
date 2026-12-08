import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/ayuda.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../ayuda_vm.dart';
import '../estado_carga.dart';
import 'marco_seccion.dart';

/// Ayuda y soporte: preguntas frecuentes desplegables y contacto de la institución.
class PaginaAyuda extends StatefulWidget {
  const PaginaAyuda({super.key});

  @override
  State<PaginaAyuda> createState() => _PaginaAyudaState();
}

class _PaginaAyudaState extends State<PaginaAyuda> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final vm = context.read<AyudaVm>();
    await vm.cargar();
    if (mounted && vm.estado == EstadoCarga.sesionVencida) context.go(Rutas.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vm = context.watch<AyudaVm>();
    final ayuda = vm.ayuda;
    return MarcoSeccion(
      titulo: TextosApp.ayudaSoporte,
      child: ayuda == null || vm.estado != EstadoCarga.listo
          ? SinContenido(estado: vm.estado, alReintentar: _cargar)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Dimensiones.espacioM,
              children: [
                Text(TextosApp.preguntasFrecuentes, style: textos.titleMedium),
                for (final pregunta in ayuda.preguntas) _Pregunta(pregunta),
                Text(TextosApp.contacto, style: textos.titleMedium),
                if (ayuda.contactos.isEmpty) Text(TextosApp.sinContacto, style: textos.bodyMedium),
                for (final contacto in ayuda.contactos) _Contacto(contacto),
              ],
            ),
    );
  }
}

class _Pregunta extends StatelessWidget {
  const _Pregunta(this.pregunta);

  final Pregunta pregunta;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimensiones.radioM),
      side: BorderSide(color: colores.outline),
    );
    return ExpansionTile(
      title: Text(pregunta.pregunta, style: Theme.of(context).textTheme.titleSmall),
      shape: forma,
      collapsedShape: forma,
      backgroundColor: colores.surface,
      collapsedBackgroundColor: colores.surface,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.centerLeft,
      childrenPadding: const EdgeInsets.all(Dimensiones.espacioM),
      children: [Text(pregunta.respuesta, style: Theme.of(context).textTheme.bodyMedium)],
    );
  }
}

class _Contacto extends StatelessWidget {
  const _Contacto(this.contacto);

  final Contacto contacto;

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: contacto.correo));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(TextosApp.correoCopiado)));
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return TarjetaApp(
      child: Row(
        spacing: Dimensiones.espacioM,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contacto.nombre, style: textos.titleSmall),
                Text(contacto.correo, style: textos.bodyMedium),
              ],
            ),
          ),
          IconButton(
            tooltip: TextosApp.copiarCorreo,
            onPressed: () => _copiar(context),
            icon: const FaIcon(IconosApp.copiar, size: Dimensiones.iconoM),
          ),
        ],
      ),
    );
  }
}
