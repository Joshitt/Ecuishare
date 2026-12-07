import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../camara_qr.dart';

/// Visor cuadrado con marco y linterna (Movil.txt, "Escanear QR").
/// La cámara se apaga al quitar el visor del árbol y al ocultarse la app.
class VisorQr extends StatefulWidget {
  const VisorQr({
    super.key,
    required this.crearCamara,
    required this.alLeer,
    required this.alAbrirAjustes,
    this.consultando = false,
  });

  final CrearCamara crearCamara;
  final ValueChanged<String> alLeer;
  final VoidCallback alAbrirAjustes;

  /// Ya se leyó un código y se espera la respuesta.
  final bool consultando;

  @override
  State<VisorQr> createState() => _VisorQrState();
}

class _VisorQrState extends State<VisorQr> {
  late final AppLifecycleListener _ciclo;
  CamaraQr? _camara;

  @override
  void initState() {
    super.initState();
    _camara = widget.crearCamara();
    // Al volver se abre otra: así se entera si el permiso cambió en los ajustes. El diálogo
    // del permiso no oculta la app, así que no la reinicia.
    _ciclo = AppLifecycleListener(onHide: _soltar, onShow: _abrir);
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _camara?.dispose();
    super.dispose();
  }

  /// Se suelta en el momento: con la app oculta ya no hay redibujos que lo hagan.
  void _soltar() {
    _camara?.dispose();
    setState(() => _camara = null);
  }

  void _abrir() => setState(() => _camara ??= widget.crearCamara());

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Dimensiones.radioVisor),
        child: ColoredBox(
          color: ColoresApp.primario,
          child: switch (_camara) {
            null => null,
            final camara => ListenableBuilder(
              // La imagen guarda su propio control: con otra cámara hay que montarla de nuevo.
              key: ObjectKey(camara),
              listenable: camara,
              builder: (context, _) => Stack(
                fit: StackFit.expand,
                children: [
                  camara.vista(widget.alLeer),
                  if (camara.sinPermiso)
                    _SinCamara(
                      mensaje: TextosApp.sinPermisoCamara,
                      accion: BotonApp(
                        texto: TextosApp.abrirAjustes,
                        tipo: TipoBoton.secundario,
                        alPresionar: widget.alAbrirAjustes,
                      ),
                    )
                  else if (camara.fallo)
                    const _SinCamara(mensaje: TextosApp.camaraNoDisponible)
                  else ...[
                    const Center(
                      child: FractionallySizedBox(
                        widthFactor: Dimensiones.proporcionMarco,
                        heightFactor: Dimensiones.proporcionMarco,
                        child: CustomPaint(painter: _Marco()),
                      ),
                    ),
                    const Positioned(
                      top: Dimensiones.espacioM,
                      left: Dimensiones.espacioM,
                      right: Dimensiones.espacioM,
                      child: Center(child: _Indicacion()),
                    ),
                    if (widget.consultando) const Center(child: CircularProgressIndicator()),
                    if (camara.linterna case final encendida?)
                      Positioned(
                        bottom: Dimensiones.espacioM,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: IconButton(
                            tooltip: TextosApp.linterna,
                            isSelected: encendida,
                            style: IconButton.styleFrom(
                              fixedSize: const Size.square(Dimensiones.botonLinterna),
                              foregroundColor: ColoresApp.sobreColor,
                              backgroundColor: encendida
                                  ? ColoresApp.acento
                                  : ColoresApp.sobreColor.withValues(alpha: 0.15),
                            ),
                            icon: const FaIcon(IconosApp.linterna, size: Dimensiones.iconoM),
                            onPressed: camara.alternarLinterna,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}

class _Indicacion extends StatelessWidget {
  const _Indicacion();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Dimensiones.espacioM, vertical: Dimensiones.espacioS),
    decoration: ShapeDecoration(shape: const StadiumBorder(), color: ColoresApp.sobreColor.withValues(alpha: 0.15)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: Dimensiones.puntoIndicador,
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: ColoresApp.acento),
          ),
        ),
        const SizedBox(width: Dimensiones.espacioS),
        Flexible(
          child: Text(
            TextosApp.colocaElQr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ColoresApp.sobreColor),
          ),
        ),
      ],
    ),
  );
}

class _SinCamara extends StatelessWidget {
  const _SinCamara({required this.mensaje, this.accion});

  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: ColoresApp.primario,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensiones.espacioL),
        child: Column(
          children: [
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ColoresApp.sobreColor),
            ),
            if (accion != null) ...[
              const SizedBox(height: Dimensiones.espacioM),
              // El botón secundario es transparente: sobre el fondo oscuro necesita el suyo.
              ColoredBox(color: ColoresApp.superficie, child: accion),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Las cuatro esquinas en "L" y la línea central con su cruz.
class _Marco extends CustomPainter {
  const _Marco();

  @override
  void paint(Canvas canvas, Size size) {
    final trazo = Paint()
      ..color = ColoresApp.acento
      ..strokeWidth = Dimensiones.grosorMarco
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final lado = size.width * 0.18;
    for (final (esquina, dx, dy) in [
      (Offset.zero, 1.0, 1.0),
      (Offset(size.width, 0), -1.0, 1.0),
      (Offset(0, size.height), 1.0, -1.0),
      (Offset(size.width, size.height), -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(esquina.dx, esquina.dy + lado * dy)
          ..lineTo(esquina.dx, esquina.dy)
          ..lineTo(esquina.dx + lado * dx, esquina.dy),
        trazo,
      );
    }
    final centro = size.center(Offset.zero);
    final fino = trazo..strokeWidth = Dimensiones.grosorBorde;
    canvas.drawLine(Offset(0, centro.dy), Offset(size.width, centro.dy), fino);
    canvas.drawLine(centro.translate(0, -Dimensiones.espacioS), centro.translate(0, Dimensiones.espacioS), fino);
  }

  @override
  bool shouldRepaint(_Marco anterior) => false;
}
