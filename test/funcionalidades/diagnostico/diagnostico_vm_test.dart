import 'package:app/datos/modelos/estado_conexion.dart';
import 'package:app/datos/repositorios/repositorio_conexion.dart';
import 'package:app/funcionalidades/diagnostico/diagnostico_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class RepositorioFalso implements RepositorioConexion {
  RepositorioFalso(this.estado);
  final EstadoConexion estado;

  @override
  Future<EstadoConexion> comprobar() async => estado;
}

void main() {
  test('empieza sin resultado y no probando', () {
    final vm = DiagnosticoVm(RepositorioFalso(const EstadoConexion(conectado: true, detalle: 'HTTP 401')));
    expect(vm.resultado, isNull);
    expect(vm.probando, isFalse);
  });

  test('probarConexion guarda el resultado y avisa a la vista', () async {
    final vm = DiagnosticoVm(RepositorioFalso(const EstadoConexion(conectado: true, detalle: 'HTTP 401')));
    var avisos = 0;
    vm.addListener(() => avisos++);

    await vm.probarConexion();

    expect(vm.resultado?.conectado, isTrue);
    expect(vm.probando, isFalse);
    expect(avisos, 2); // al empezar y al terminar
  });
}
