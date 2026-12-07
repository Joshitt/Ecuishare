import 'package:app/funcionalidades/qr/camara_qr.dart';
import 'package:flutter/widgets.dart';

/// Cámara de mentira: las pruebas "muestran" códigos con [leer].
class CamaraFalsa extends CamaraQr {
  CamaraFalsa({this.sinPermiso = false, this.linterna});

  @override
  bool sinPermiso;
  @override
  bool fallo = false;
  @override
  bool? linterna;

  bool cerrada = false;
  ValueChanged<String>? _alLeer;

  void leer(String codigo) => _alLeer!(codigo);

  @override
  Widget vista(ValueChanged<String> alLeer) {
    _alLeer = alLeer;
    return const SizedBox.expand();
  }

  @override
  Future<void> alternarLinterna() async {
    linterna = !linterna!;
    notifyListeners();
  }

  @override
  void dispose() {
    cerrada = true;
    super.dispose();
  }
}
