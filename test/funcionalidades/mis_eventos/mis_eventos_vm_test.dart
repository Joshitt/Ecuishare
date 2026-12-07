import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/mis_eventos_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepositorioFalso implements RepositorioEventos {
  _RepositorioFalso(this.alPedir);

  Future<List<Evento>> Function() alPedir;

  @override
  Future<List<Evento>> misEventos() => alPedir();
}

final _ahora = DateTime(2026, 11, 20, 12);

Evento _evento(String nombre, {required DateTime inicio, EstadoEvento estado = EstadoEvento.confirmado}) => Evento(
      id: nombre.hashCode,
      nombre: nombre,
      lugar: 'Sala 01',
      inicio: inicio,
      fin: inicio.add(const Duration(hours: 2)),
      devolucion: inicio.add(const Duration(hours: 3)),
      estado: estado,
    );

MisEventosVm _vm(RepositorioEventos repositorio) => MisEventosVm(repositorio, reloj: () => _ahora);

void main() {
  test('separa próximos (el más cercano primero) y pasados (el más reciente primero)', () async {
    final vm = _vm(_RepositorioFalso(() async => [
          _evento('lejano', inicio: DateTime(2026, 12, 10)),
          _evento('antiguo', inicio: DateTime(2026, 10, 1)),
          _evento('cercano', inicio: DateTime(2026, 11, 26), estado: EstadoEvento.pendiente),
          _evento('reciente', inicio: DateTime(2026, 11, 19)),
          // Empezó hace una hora y aún no vence su devolución.
          _evento('en curso', inicio: DateTime(2026, 11, 20, 11), estado: EstadoEvento.enPrestamo),
        ]));

    await vm.cargar();

    expect(vm.estado, EstadoMisEventos.listo);
    expect(vm.proximos.map((e) => e.nombre), ['en curso', 'cercano', 'lejano']);
    expect(vm.pasados.map((e) => e.nombre), ['reciente', 'antiguo']);
  });

  test('un evento cerrado es pasado aunque su fecha no haya llegado', () async {
    const cerrados = [
      EstadoEvento.devuelto,
      EstadoEvento.cancelado,
      EstadoEvento.rechazado,
      EstadoEvento.expirado,
      EstadoEvento.noRecogido,
    ];
    final vm = _vm(_RepositorioFalso(() async => [
          for (final estado in EstadoEvento.values) _evento(estado.name, inicio: DateTime(2026, 12, 1), estado: estado),
        ]));

    await vm.cargar();

    expect(vm.pasados.map((e) => e.estado), unorderedEquals(cerrados));
    expect(vm.proximos, hasLength(4));
  });

  test('un fallo deja el estado que corresponde y reintentar vuelve a cargar', () async {
    final fallos = <Exception, EstadoMisEventos>{
      Exception('sin red'): EstadoMisEventos.error,
      const FuncionNoDisponible(): EstadoMisEventos.noDisponible,
      const SesionVencida(): EstadoMisEventos.sesionVencida,
    };
    for (final MapEntry(key: fallo, value: esperado) in fallos.entries) {
      final repositorio = _RepositorioFalso(() async => throw fallo);
      final vm = _vm(repositorio);

      await vm.cargar();
      expect(vm.estado, esperado);

      repositorio.alPedir = () async => [];
      final reintento = vm.cargar();
      expect(vm.estado, EstadoMisEventos.cargando);
      await reintento;
      expect(vm.estado, EstadoMisEventos.listo);
    }
  });
}
