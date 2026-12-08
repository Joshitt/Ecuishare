import 'dart:async';

import 'package:app/datos/modelos/detalle_evento.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/mis_eventos/cancelacion_vm.dart';
import 'package:app/funcionalidades/mis_eventos/detalle_evento_vm.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Envio = ({int id, String motivo, ({int ocupacionId, int cantidad})? unidades, String clave});

class _Cancelaciones implements RepositorioCancelaciones {
  final envios = <_Envio>[];
  Future<void> Function() responder = () async {};

  @override
  Future<void> cancelar(
    int id, {
    required String motivo,
    ({int ocupacionId, int cantidad})? unidades,
    required String clave,
  }) {
    envios.add((id: id, motivo: motivo, unidades: unidades, clave: clave));
    return responder();
  }
}

class _Detalles implements RepositorioDetalleEvento {
  _Detalles(this.valor);

  final DetalleEvento valor;

  @override
  Future<DetalleEvento> detalle(int id) async => valor;
}

const _proyectores = ArticuloEvento(
  ocupacionId: 7,
  nombre: 'Proyector',
  esEspacio: false,
  unidades: 3,
  estado: EstadoUnidades.reservado,
  entregadas: 0,
);

const _sala = ArticuloEvento(
  ocupacionId: 8,
  nombre: 'Sala 01',
  esEspacio: true,
  unidades: 1,
  estado: EstadoUnidades.reservado,
  entregadas: 0,
);

final _recogida = DateTime(2026, 11, 26, 9);

DetalleEvento _detalle([List<ArticuloEvento> articulos = const [_sala, _proyectores]]) => DetalleEvento(
      evento: Evento(
        id: 12,
        nombre: 'Encuentro',
        lugar: 'Sala 01',
        inicio: DateTime(2026, 11, 26, 10),
        fin: DateTime(2026, 11, 26, 14),
        devolucion: DateTime(2026, 11, 26, 15),
        estado: EstadoEvento.confirmado,
      ),
      objetivo: 'Compartir proyectos',
      recogida: _recogida,
      partes: [ParteEvento(area: 'Audiovisuales', estado: EstadoEvento.confirmado, articulos: articulos)],
      plazoCancelacion: PlazoCancelacion(tardiaDesde: DateTime(2026, 11, 25, 9), registraFalta: true),
    );

/// Como la crea el detalle ya cargado.
Future<CancelacionVm> _vm(
  _Cancelaciones repositorio, {
  ArticuloEvento? articulo,
  DetalleEvento? detalle,
  DateTime? ahora,
}) async {
  final vm = DetalleEventoVm(
    _Detalles(detalle ?? _detalle()),
    12,
    cancelaciones: repositorio,
    reloj: () => ahora ?? DateTime(2026, 11, 20),
  );
  await vm.cargar();
  return vm.cancelacion(articulo);
}

void main() {
  test('el detalle solo ofrece cancelar antes de la recogida', () async {
    for (final (ahora, esperado) in [(DateTime(2026, 11, 26, 8), true), (_recogida, false)]) {
      final vm = DetalleEventoVm(_Detalles(_detalle()), 12, cancelaciones: _Cancelaciones(), reloj: () => ahora);
      await vm.cargar();

      expect(vm.puedeCancelar, esperado, reason: '$ahora');
    }
  });

  test('sin motivo no se envía nada', () async {
    final repositorio = _Cancelaciones();
    final vm = await _vm(repositorio);

    vm.escribirMotivo('   ');
    expect(vm.puedeConfirmar, isFalse);
    await vm.confirmar();

    expect(repositorio.envios, isEmpty);
  });

  test('cancela el evento completo con el motivo', () async {
    final repositorio = _Cancelaciones();
    final vm = await _vm(repositorio);

    vm.escribirMotivo('  Se suspendió  ');
    await vm.confirmar();

    expect(vm.estado, EstadoCancelacion.enviada);
    expect(repositorio.envios.single.id, 12);
    expect(repositorio.envios.single.motivo, 'Se suspendió');
    expect(repositorio.envios.single.unidades, isNull);
  });

  test('de un artículo cancela solo las unidades elegidas, entre 1 y las que tiene', () async {
    final repositorio = _Cancelaciones();
    final vm = await _vm(repositorio, articulo: _proyectores);

    expect(vm.cantidad, 1);
    vm.elegirCantidad(9);
    expect(vm.cantidad, 3);
    vm.elegirCantidad(0);
    expect(vm.cantidad, 1);
    vm.elegirCantidad(2);
    vm.escribirMotivo('Sobran');
    await vm.confirmar();

    expect(vm.esTotal, isFalse);
    expect(repositorio.envios.single.unidades, (ocupacionId: 7, cantidad: 2));
  });

  test('si lo elegido es todo lo que queda, se cancela el evento completo', () async {
    final repositorio = _Cancelaciones();
    final vm = await _vm(repositorio, articulo: _proyectores, detalle: _detalle([_proyectores]));

    vm.elegirCantidad(3);
    vm.escribirMotivo('Ya no');
    expect(vm.esTotal, isTrue);
    await vm.confirmar();

    expect(repositorio.envios.single.unidades, isNull);
  });

  test('advierte la falta solo pasado el límite', () async {
    expect((await _vm(_Cancelaciones(), ahora: DateTime(2026, 11, 25, 8))).dejaFalta, isFalse);
    expect((await _vm(_Cancelaciones(), ahora: DateTime(2026, 11, 25, 10))).dejaFalta, isTrue);
  });

  test('mientras envía no se puede confirmar otra vez', () async {
    final respuesta = Completer<void>();
    final repositorio = _Cancelaciones()..responder = () => respuesta.future;
    final vm = await _vm(repositorio)
      ..escribirMotivo('Ya no');

    final envio = vm.confirmar();
    expect(vm.estado, EstadoCancelacion.enviando);
    expect(vm.puedeConfirmar, isFalse);
    await vm.confirmar();
    respuesta.complete();
    await envio;

    expect(repositorio.envios, hasLength(1));
  });

  test('un reintento lleva la misma clave; si cambia lo que se pide, otra', () async {
    final repositorio = _Cancelaciones()..responder = () async => throw Exception('sin red');
    final vm = await _vm(repositorio, articulo: _proyectores)
      ..escribirMotivo('Sobran');

    await vm.confirmar();
    await vm.confirmar();
    vm.elegirCantidad(2);
    await vm.confirmar();

    final claves = repositorio.envios.map((e) => e.clave).toList();
    expect(claves[1], claves[0]);
    expect(claves[2], isNot(claves[0]));
  });

  test('cada fallo deja su estado, con el aviso del servidor si la rechaza', () async {
    final fallos = <Exception, EstadoCancelacion>{
      const SolicitudRechazada('La recogida ya comenzó.'): EstadoCancelacion.rechazada,
      Exception('sin red'): EstadoCancelacion.error,
      const FuncionNoDisponible(): EstadoCancelacion.noDisponible,
      const SesionVencida(): EstadoCancelacion.sesionVencida,
    };

    for (final MapEntry(key: fallo, value: esperado) in fallos.entries) {
      final vm = await _vm(_Cancelaciones()..responder = () async => throw fallo)
        ..escribirMotivo('Ya no');

      await vm.confirmar();

      expect(vm.estado, esperado);
      expect(vm.aviso, esperado == EstadoCancelacion.rechazada ? 'La recogida ya comenzó.' : isNull);
    }
  });
}
