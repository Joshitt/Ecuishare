import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../camara_qr.dart';

/// La cámara del teléfono (RF-14). Sin prueba automática: necesita uno real.
class CamaraDispositivo extends CamaraQr {
  CamaraDispositivo() {
    _control.addListener(_alCambiar);
  }

  final _control = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  (bool, bool, bool?) _visto = (false, false, null);

  @override
  bool get sinPermiso => _control.value.error?.errorCode == MobileScannerErrorCode.permissionDenied;

  @override
  bool get fallo => _control.value.error != null && !sinPermiso;

  @override
  bool? get linterna => switch (_control.value.torchState) {
    TorchState.unavailable => null,
    final estado => estado == TorchState.on,
  };

  /// Solo avisa de lo que se dibuja: el control cambia también mientras la vista se construye.
  void _alCambiar() {
    final ahora = (sinPermiso, fallo, linterna);
    if (ahora == _visto) return;
    _visto = ahora;
    notifyListeners();
  }

  @override
  Widget vista(ValueChanged<String> alLeer) => MobileScanner(
    controller: _control,
    onDetect: (captura) {
      final leido = captura.barcodes.map((codigo) => codigo.rawValue).nonNulls.firstOrNull;
      if (leido != null) alLeer(leido);
    },
    // Los avisos de permiso y de fallo los dibuja el visor.
    errorBuilder: (_, _) => const SizedBox.shrink(),
    placeholderBuilder: (_) => const SizedBox.shrink(),
  );

  @override
  Future<void> alternarLinterna() => _control.toggleTorch();

  @override
  void dispose() {
    _control.removeListener(_alCambiar);
    _control.dispose();
    super.dispose();
  }
}
