import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/funcionalidades/autenticacion/arranque_vm.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _RepositorioFalso implements RepositorioAutenticacion {
  _RepositorioFalso(this.alRecuperar);

  /// Lo que pasa al recuperar la sesión; cada prueba lo decide.
  Future<Sesion?> Function() alRecuperar;

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion?> recuperarSesion() => alRecuperar();

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

const _sesion = Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

void main() {
  test('con sesión recuperada manda a Mis eventos con el nombre', () async {
    final vm = ArranqueVm(_RepositorioFalso(() async => _sesion));
    expect(vm.estado, EstadoArranque.cargando);

    await vm.recuperar();

    expect(vm.estado, EstadoArranque.conSesion);
    expect(vm.sesion?.nombre, 'Usuario');
  });

  test('sin sesión manda al inicio de sesión', () async {
    final vm = ArranqueVm(_RepositorioFalso(() async => null));

    await vm.recuperar();

    expect(vm.estado, EstadoArranque.sinSesion);
    expect(vm.sesion, isNull);
  });

  test('con fallo queda en error y reintentar vuelve a intentarlo', () async {
    final repositorio = _RepositorioFalso(() async => throw http.ClientException('sin red'));
    final vm = ArranqueVm(repositorio);

    await vm.recuperar();
    expect(vm.estado, EstadoArranque.error);

    repositorio.alRecuperar = () async => _sesion;
    final reintento = vm.recuperar();
    expect(vm.estado, EstadoArranque.cargando);
    await reintento;
    expect(vm.estado, EstadoArranque.conSesion);
  });
}
