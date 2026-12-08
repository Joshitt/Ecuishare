import 'package:flutter/widgets.dart';

/// Lo que la pantalla necesita de la cámara. Así las pruebas usan una falsa.
/// Avisa cuando cambian el permiso, el fallo o la linterna.
abstract class CamaraQr extends ChangeNotifier {
  /// El usuario no ha permitido usar la cámara.
  bool get sinPermiso;

  /// La cámara no abrió por otra causa.
  bool get fallo;

  /// Si está encendida, o `null` cuando el teléfono no tiene linterna.
  bool? get linterna;

  /// La imagen en vivo; llama a [alLeer] con el texto de cada QR que ve.
  Widget vista(ValueChanged<String> alLeer);

  Future<void> alternarLinterna();
}

typedef CrearCamara = CamaraQr Function();
