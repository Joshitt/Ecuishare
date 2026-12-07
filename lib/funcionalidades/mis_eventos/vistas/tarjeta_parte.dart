import 'package:flutter/material.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../datos/modelos/detalle_evento.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import 'etiqueta_estado.dart';

/// Lo pedido a un área: su estado y cómo va cada artículo (RF-43.3).
class TarjetaParte extends StatelessWidget {
  const TarjetaParte(this.parte, {super.key, this.alCancelar});

  final ParteEvento parte;

  /// Nulo cuando el evento ya no admite cancelaciones (RF-84).
  final ValueChanged<ArticuloEvento>? alCancelar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final motivo = parte.motivoRechazo;
    return TarjetaApp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(parte.area, style: textos.titleMedium)),
              const SizedBox(width: Dimensiones.espacioS),
              EtiquetaEstado(parte.estado),
            ],
          ),
          if (motivo != null) ...[
            const SizedBox(height: Dimensiones.espacioS),
            AvisoLinea(mensaje: TextosApp.motivoRechazo(motivo)),
          ],
          for (final articulo in parte.articulos) ...[
            const SizedBox(height: Dimensiones.espacioM),
            Text(articulo.nombre, style: textos.bodyLarge),
            if (articulo.esEspacio)
              Text(TextosApp.espacio, style: textos.labelMedium?.copyWith(color: ColoresApp.secundario)),
            Text(
              TextosApp.unidades(articulo.unidades, _situacion(articulo.estado)),
              style: textos.bodySmall?.copyWith(color: ColoresApp.textoSecundario),
            ),
            if (alCancelar != null && articulo.cancelablePorSeparado)
              Align(
                alignment: Alignment.centerLeft,
                child: BotonApp(
                  texto: TextosApp.cancelarArticulo,
                  tipo: TipoBoton.texto,
                  alPresionar: () => alCancelar!(articulo),
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _situacion(EstadoUnidades estado) => switch (estado) {
        EstadoUnidades.porAprobar => TextosApp.unidadesPorAprobar,
        EstadoUnidades.reservado => TextosApp.unidadesReservado,
        EstadoUnidades.enPrestamo => TextosApp.unidadesEnPrestamo,
        EstadoUnidades.devuelto => TextosApp.unidadesDevuelto,
        EstadoUnidades.cancelado => TextosApp.unidadesCancelado,
        EstadoUnidades.rechazado => TextosApp.unidadesRechazado,
        EstadoUnidades.expirado => TextosApp.unidadesExpirado,
        EstadoUnidades.desplazado => TextosApp.unidadesDesplazado,
        EstadoUnidades.cedido => TextosApp.unidadesCedido,
        EstadoUnidades.noRecogido => TextosApp.unidadesNoRecogido,
        EstadoUnidades.noEntregado => TextosApp.unidadesNoEntregado,
      };
}
