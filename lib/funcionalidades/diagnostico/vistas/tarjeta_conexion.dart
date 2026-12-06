import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/etiqueta_entorno.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../diagnostico_vm.dart';

/// Botón + resultado para saber si la app llega al servidor del entorno actual.
class TarjetaConexion extends StatelessWidget {
  const TarjetaConexion({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiagnosticoVm>();
    final resultado = vm.resultado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EtiquetaEntorno(),
        const SizedBox(height: Dimensiones.espacioS),
        BotonApp(
          texto: TextosApp.probarConexion,
          icono: IconosApp.servidor,
          tipo: TipoBoton.secundario,
          cargando: vm.probando,
          alPresionar: vm.probarConexion,
        ),
        if (resultado != null) ...[
          const SizedBox(height: Dimensiones.espacioS),
          resultado.conectado
              ? AvisoLinea(
                  mensaje: '${TextosApp.conectado} (${resultado.detalle})',
                  tipo: TipoAviso.exito,
                )
              : AvisoLinea(
                  mensaje: '${TextosApp.sinConexionServidor} (${resultado.detalle}). '
                      '${TextosApp.ayudaConexionLocal}',
                ),
        ],
      ],
    );
  }
}
