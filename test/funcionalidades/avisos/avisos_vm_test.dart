import 'package:app/datos/modelos/aviso.dart';
import 'package:app/datos/repositorios/repositorio_avisos.dart';
import 'package:app/funcionalidades/avisos/avisos_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _Avisos implements RepositorioAvisos {
  _Avisos(this.paginas);

  /// La primera es la que devuelve `avisos`; las demás, `anteriores`.
  final List<List<Aviso>> paginas;
  final pedidas = <int>[];

  @override
  Future<Bandeja> avisos() async => (avisos: paginas.first, sinLeer: 0);

  @override
  Future<List<Aviso>> anteriores(int pagina) async {
    pedidas.add(pagina);
    return pagina <= paginas.length ? paginas[pagina - 1] : const [];
  }

  @override
  Future<void> marcarLeido(int id) async {}

  @override
  Future<void> marcarTodos() async {}
}

Aviso _aviso(int id, DateTime fecha) => Aviso(id: id, titulo: 't', mensaje: 'm', fecha: fecha, leido: true);

void main() {
  test('trae los avisos más antiguos, sin repetir, hasta que no quedan (RF-82)', () async {
    final repositorio = _Avisos([
      [_aviso(3, DateTime(2026, 11, 3)), _aviso(2, DateTime(2026, 11, 2))],
      // Al llegar uno nuevo, la página siguiente repite el último de la anterior.
      [_aviso(2, DateTime(2026, 11, 2)), _aviso(1, DateTime(2026, 11, 1))],
    ]);
    final vm = AvisosVm(repositorio, reloj: () => DateTime(2026, 11, 23));
    await vm.cargar();

    await vm.cargarMas();
    await vm.cargarMas();
    await vm.cargarMas();

    expect(vm.avisos.map((a) => a.id), [3, 2, 1]);
    expect(repositorio.pedidas, [2, 3]);
  });

  test('no muestra los de hace más de 12 meses ni sigue pidiendo después de ellos', () async {
    final repositorio = _Avisos([
      [_aviso(3, DateTime(2026, 11, 3))],
      [_aviso(2, DateTime(2025, 11, 24)), _aviso(1, DateTime(2025, 11, 22))],
    ]);
    final vm = AvisosVm(repositorio, reloj: () => DateTime(2026, 11, 23));
    await vm.cargar();

    await vm.cargarMas();
    await vm.cargarMas();

    expect(vm.avisos.map((a) => a.id), [3, 2]);
    expect(repositorio.pedidas, [2]);
  });
}
