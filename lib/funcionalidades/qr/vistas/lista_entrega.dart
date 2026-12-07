import 'package:flutter/material.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/entrega_qr.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Lo que está por recibirse, con lo excluido marcado y su motivo (RF-13).
class ListaEntrega extends StatelessWidget {
  const ListaEntrega({
    super.key,
    required this.articulos,
    required this.enviando,
    required this.alConfirmar,
    required this.alEscanearOtro,
  });

  final List<ArticuloEntrega> articulos;
  final bool enviando;
  final VoidCallback alConfirmar;
  final VoidCallback alEscanearOtro;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(TextosApp.revisaLoQueRecibes, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: Dimensiones.espacioM),
        for (final articulo in articulos) ...[
          _Renglon(articulo),
          const SizedBox(height: Dimensiones.espacioS),
        ],
        const SizedBox(height: Dimensiones.espacioM),
        BotonApp(texto: TextosApp.confirmarRecepcion, cargando: enviando, alPresionar: alConfirmar),
        BotonApp(texto: TextosApp.escanearOtro, tipo: TipoBoton.texto, alPresionar: enviando ? null : alEscanearOtro),
      ],
    );
  }
}

class _Renglon extends StatelessWidget {
  const _Renglon(this.articulo);

  final ArticuloEntrega articulo;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final error = textos.bodyMedium?.copyWith(color: ColoresApp.error);
    return TarjetaApp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(articulo.nombre, style: textos.titleMedium)),
              // Con texto además de color, para que no dependa de distinguirlo.
              if (articulo.excluidas > 0)
                Text(TextosApp.excluido, style: textos.titleSmall?.copyWith(color: ColoresApp.error)),
            ],
          ),
          if (articulo.cantidad > 0) Text(TextosApp.recibes(articulo.cantidad), style: textos.bodyMedium),
          if (articulo.excluidas > 0) ...[
            Text(TextosApp.noSeEntregan(articulo.excluidas), style: error),
            if (articulo.motivo case final motivo?) Text(TextosApp.motivoExclusion(motivo), style: error),
          ],
        ],
      ),
    );
  }
}
