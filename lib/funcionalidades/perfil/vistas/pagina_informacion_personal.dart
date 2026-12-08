import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/rutas.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../estado_carga.dart';
import '../informacion_personal_vm.dart';
import 'marco_seccion.dart';

/// Información personal (RF-07): nombre y correo se ven; el teléfono se edita.
class PaginaInformacionPersonal extends StatefulWidget {
  const PaginaInformacionPersonal({super.key});

  @override
  State<PaginaInformacionPersonal> createState() => _PaginaInformacionPersonalState();
}

class _PaginaInformacionPersonalState extends State<PaginaInformacionPersonal> {
  final _telefono = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  @override
  void dispose() {
    _telefono.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final vm = context.read<InformacionPersonalVm>();
    await vm.cargar();
    if (!mounted) return;
    _telefono.text = vm.perfil?.telefono ?? '';
    if (vm.estado == EstadoCarga.sesionVencida) context.go(Rutas.inicio);
  }

  Future<void> _guardar() async {
    final vm = context.read<InformacionPersonalVm>();
    final guardado = await vm.guardar();
    if (!mounted) return;
    if (vm.estado == EstadoCarga.sesionVencida) {
      context.go(Rutas.inicio);
    } else if (guardado) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(TextosApp.telefonoGuardado)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InformacionPersonalVm>();
    final perfil = vm.perfil;
    return MarcoSeccion(
      titulo: TextosApp.informacionPersonal,
      child: perfil == null || vm.estado != EstadoCarga.listo
          ? SinContenido(estado: vm.estado, alReintentar: _cargar)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Dimensiones.espacioM,
              children: [
                TarjetaApp(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Dimensiones.espacioM,
                    children: [
                      _Dato(etiqueta: TextosApp.nombre, valor: perfil.nombreCompleto),
                      _Dato(etiqueta: TextosApp.correoElectronico, valor: perfil.correo),
                    ],
                  ),
                ),
                CampoTextoApp(
                  controlador: _telefono,
                  habilitado: !vm.guardando,
                  etiqueta: TextosApp.telefono,
                  icono: IconosApp.telefono,
                  teclado: TextInputType.phone,
                  maximo: 20,
                  alCambiar: vm.cambiarTelefono,
                ),
                if (vm.mensajeError != null) AvisoLinea(mensaje: vm.mensajeError!),
                BotonApp(
                  texto: TextosApp.guardar,
                  cargando: vm.guardando,
                  alPresionar: vm.puedeGuardar ? _guardar : null,
                ),
              ],
            ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: textos.bodySmall),
        Text(valor, style: textos.titleMedium),
      ],
    );
  }
}
