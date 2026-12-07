import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/detalle_evento_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepositorioFalso implements RepositorioDetalleEvento {
  _RepositorioFalso(this.alPedir);

  Future<DetalleEvento> Function(int id) alPedir;

  @override
  Future<DetalleEvento> detalle(int id) => alPedir(id);
}

DetalleEvento _detalle(int id) => DetalleEvento(
      evento: Evento(
        id: id,
        nombre: 'Encuentro',
        lugar: 'Sala 01',
        inicio: DateTime(2026, 11, 26, 10),
        fin: DateTime(2026, 11, 26, 14),
        devolucion: DateTime(2026, 11, 26, 15),
        estado: EstadoEvento.confirmado,
      ),
      objetivo: 'Compartir proyectos',
      recogida: DateTime(2026, 11, 26, 9),
      partes: const [],
    );

void main() {
  test('carga el detalle del evento pedido', () async {
    final vm = DetalleEventoVm(_RepositorioFalso((id) async => _detalle(id)), 12);

    await vm.cargar();

    expect(vm.estado, EstadoDetalle.listo);
    expect(vm.detalle!.evento.id, 12);
  });

  test('un fallo deja el estado que corresponde y reintentar vuelve a cargar', () async {
    final fallos = <Exception, EstadoDetalle>{
      Exception('sin red'): EstadoDetalle.error,
      const FuncionNoDisponible(): EstadoDetalle.noDisponible,
      const SesionVencida(): EstadoDetalle.sesionVencida,
    };
    for (final MapEntry(key: fallo, value: esperado) in fallos.entries) {
      final repositorio = _RepositorioFalso((_) async => throw fallo);
      final vm = DetalleEventoVm(repositorio, 12);

      await vm.cargar();
      expect(vm.estado, esperado);

      repositorio.alPedir = (id) async => _detalle(id);
      final reintento = vm.cargar();
      expect(vm.estado, EstadoDetalle.cargando);
      await reintento;
      expect(vm.estado, EstadoDetalle.listo);
    }
  });
}
