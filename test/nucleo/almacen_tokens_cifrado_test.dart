import 'package:app/nucleo/almacen_tokens_cifrado.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('al borrar la sesión se borra también el QR pendiente', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    const almacen = AlmacenTokensCifrado();
    await almacen.guardar(acceso: 'a', renovacion: 'r');
    await almacen.guardarPendiente('pendiente');
    expect(await almacen.leerPendiente(), 'pendiente');

    await almacen.borrar();

    expect(await almacen.leerPendiente(), isNull);
    expect(await almacen.leerRenovacion(), isNull);
  });
}
