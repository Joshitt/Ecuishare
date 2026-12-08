import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/detalle_evento_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _Servidor implements RepositorioDetalleEvento, RepositorioDecisiones {
  final envios = <({List<int> cambios, String clave})>[];
  int consultas = 0;
  EstadoUnidades unidades = EstadoUnidades.reservado;
  Future<void> Function() responder = () async {};

  @override
  Future<DetalleEvento> detalle(int id) async {
    consultas++;
    return DetalleEvento(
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
      partes: [
        ParteEvento(area: 'Audiovisuales', estado: EstadoEvento.confirmado, articulos: [
          ArticuloEvento(
            ocupacionId: 7,
            nombre: 'Proyector',
            esEspacio: false,
            unidades: 1,
            estado: unidades,
            entregadas: 0,
          ),
        ]),
      ],
      porDecidir: const [CambioPorDecidir(id: 31, motivo: 'Mantenimiento')],
    );
  }

  @override
  Future<void> continuar(int id, {required List<int> cambios, required String clave}) async {
    envios.add((cambios: cambios, clave: clave));
    await responder();
  }
}

Future<DetalleEventoVm> _cargada(_Servidor servidor) async {
  final vm = DetalleEventoVm(servidor, 12, decisiones: servidor);
  await vm.cargar();
  return vm;
}

void main() {
  test('continuar responde los cambios mostrados y vuelve a consultar el detalle', () async {
    final servidor = _Servidor();
    final vm = await _cargada(servidor);
    expect(vm.puedeContinuar, isTrue);

    await vm.continuar();

    expect(servidor.envios.single.cambios, [31]);
    expect(vm.estadoContinuar, EstadoContinuar.enviado);
    expect(servidor.consultas, 2);
  });

  test('sin unidades que conservar no se ofrece continuar (RF-47.2)', () async {
    final servidor = _Servidor()..unidades = EstadoUnidades.cancelado;

    final vm = await _cargada(servidor);
    await vm.continuar();

    expect(vm.puedeContinuar, isFalse);
    expect(servidor.envios, isEmpty);
  });

  test('tras un fallo de conexión, reintentar lleva la misma clave', () async {
    final servidor = _Servidor()..responder = () async => throw Exception('sin red');
    final vm = await _cargada(servidor);

    await vm.continuar();
    expect(vm.estadoContinuar, EstadoContinuar.error);
    await vm.continuar();

    expect(servidor.envios.first.clave, servidor.envios.last.clave);
    expect(servidor.consultas, 1);
  });

  test('si la sesión ya no se puede renovar al continuar, lo informa', () async {
    final vm = await _cargada(_Servidor()..responder = () async => throw const SesionVencida());

    await vm.continuar();

    expect(vm.estado, EstadoDetalle.sesionVencida);
  });
}
