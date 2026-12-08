import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../nucleo/tema/colores.dart';
import '../../nucleo/tema/dimensiones.dart';

/// Recuadro de un artículo del catálogo: su foto o, si no tiene o no llega, [icono].
class FotoArticulo extends StatefulWidget {
  const FotoArticulo({super.key, required this.url, required this.icono, required this.cargar});

  /// `foto_url` del catálogo; `null` si el artículo no tiene foto.
  final String? url;
  final FaIconData icono;
  final Future<Uint8List?> Function(String url) cargar;

  @override
  State<FotoArticulo> createState() => _FotoArticuloState();
}

class _FotoArticuloState extends State<FotoArticulo> {
  Future<Uint8List?>? _imagen;

  @override
  void initState() {
    super.initState();
    _pedir();
  }

  @override
  void didUpdateWidget(FotoArticulo anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.url != widget.url) _pedir();
  }

  void _pedir() => _imagen = widget.url == null ? null : widget.cargar(widget.url!);

  @override
  Widget build(BuildContext context) {
    final icono = Center(child: FaIcon(widget.icono, color: ColoresApp.secundario));
    // Se decodifica al tamaño en que se ve, no al de la cámara.
    final ancho = (Dimensiones.bloqueIcono * 2 * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(Dimensiones.radioM),
      child: Container(
        width: Dimensiones.bloqueIcono,
        height: Dimensiones.bloqueIcono,
        color: ColoresApp.fondoSuave,
        child: FutureBuilder<Uint8List?>(
          future: _imagen,
          builder: (context, foto) => foto.data == null
              ? icono
              : Image.memory(
                  foto.data!,
                  fit: BoxFit.cover,
                  cacheWidth: ancho,
                  errorBuilder: (_, _, _) => icono,
                ),
        ),
      ),
    );
  }
}
