import 'dart:async';

import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/intervalo_rechazado.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/funcionalidades/nuevo_evento/nuevo_evento_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _CatalogoFalso implements RepositorioCatalogo {
  Future<List<Espacio>> Function() alPedir = () async => const [_sala];
  final pedidos = <(DateTime, DateTime)>[];

  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) {
    pedidos.add((recogida, devolucion));
    return alPedir();
  }
}

const _sala = Espacio(id: 1, nombre: 'Sala 01');
final _ahora = DateTime(2026, 12, 7, 12);

DateTime _dia10(int hora) => DateTime(2026, 12, 10, hora);

NuevoEventoVm _vm([_CatalogoFalso? catalogo]) => NuevoEventoVm(catalogo ?? _CatalogoFalso(), reloj: () => _ahora);

/// Todo válido menos el espacio: recogida 9, inicio 10, fin 12, devolución 13.
void _llenar(NuevoEventoVm vm) {
  vm
    ..cambiarNombre('Encuentro')
    ..cambiarObjetivo('Compartir proyectos')
    ..cambiarJustificacion('Fin de semestre')
    ..cambiarInicio(_dia10(10))
    ..cambiarFin(_dia10(12))
    ..cambiarRecogida(_dia10(9))
    ..cambiarDevolucion(_dia10(13));
}

void main() {
  test('"Continuar" solo se habilita con todo lleno, incluido el espacio', () {
    final vm = _vm();
    _llenar(vm);
    expect(vm.puedeContinuar, isFalse);

    vm.elegirEspacio(_sala);
    expect(vm.puedeContinuar, isTrue);

    // Un texto en blanco no cuenta.
    for (final cambiar in [vm.cambiarNombre, vm.cambiarObjetivo, vm.cambiarJustificacion]) {
      cambiar('   ');
      expect(vm.puedeContinuar, isFalse);
      cambiar('Algo');
      expect(vm.puedeContinuar, isTrue);
    }
  });

  test('señala la fecha que falla: inicio, fin, recogida o devolución', () {
    final vm = _vm()..elegirEspacio(_sala);
    _llenar(vm);
    vm.elegirEspacio(_sala);
    List<bool> errores() => [vm.inicioNoFuturo, vm.finNoPosterior, vm.recogidaTardia, vm.devolucionTemprana];
    expect(errores(), [false, false, false, false]);

    vm.cambiarInicio(_ahora);
    expect(vm.inicioNoFuturo, isTrue);
    expect(vm.puedeContinuar, isFalse);
    vm.cambiarInicio(_dia10(10));

    vm.cambiarFin(_dia10(10));
    expect(errores(), [false, true, false, false]);
    expect(vm.puedeContinuar, isFalse);
    vm.cambiarFin(_dia10(12));

    vm.cambiarRecogida(_dia10(11));
    expect(errores(), [false, false, true, false]);
    vm.cambiarRecogida(_dia10(9));

    vm.cambiarDevolucion(_dia10(11));
    expect(errores(), [false, false, false, true]);
    expect(vm.puedeElegirEspacio, isTrue);
  });

  test('recoger al inicio y devolver al fin es válido (RF-37.4)', () {
    final vm = _vm();
    _llenar(vm);
    vm
      ..cambiarRecogida(_dia10(10))
      ..cambiarDevolucion(_dia10(12))
      ..elegirEspacio(_sala);

    expect(vm.puedeContinuar, isTrue);
  });

  test('sin recogida y devolución, o con un intervalo al revés, no se puede elegir espacio', () async {
    final catalogo = _CatalogoFalso();
    final vm = _vm(catalogo);
    expect(vm.puedeElegirEspacio, isFalse);

    vm.cambiarRecogida(_dia10(9));
    expect(vm.puedeElegirEspacio, isFalse);
    vm.cambiarDevolucion(_dia10(9));
    expect(vm.puedeElegirEspacio, isFalse);

    await vm.cargarEspacios();
    expect(catalogo.pedidos, isEmpty);
  });

  test('pide los espacios libres entre la recogida y la devolución', () async {
    final catalogo = _CatalogoFalso();
    final vm = _vm(catalogo);
    _llenar(vm);

    await vm.cargarEspacios();

    expect(catalogo.pedidos, [(_dia10(9), _dia10(13))]);
    expect(vm.estadoEspacios, EstadoEspacios.listo);
    expect(vm.espacios, const [_sala]);
  });

  test('si cambian la recogida o la devolución, el espacio elegido se descarta', () {
    final vm = _vm();
    _llenar(vm);

    vm.elegirEspacio(_sala);
    vm.cambiarInicio(_dia10(11));
    vm.cambiarRecogida(_dia10(9));
    expect(vm.espacio, _sala, reason: 'el intervalo no cambió');

    vm.cambiarRecogida(_dia10(8));
    expect(vm.espacio, isNull);

    vm.elegirEspacio(_sala);
    vm.cambiarDevolucion(_dia10(14));
    expect(vm.espacio, isNull);
  });

  test('una respuesta de un intervalo anterior se ignora', () async {
    final respuesta = Completer<List<Espacio>>();
    final catalogo = _CatalogoFalso()..alPedir = (() => respuesta.future);
    final vm = _vm(catalogo);
    _llenar(vm);

    final carga = vm.cargarEspacios();
    vm.cambiarRecogida(_dia10(8));
    respuesta.complete(const [_sala]);
    await carga;

    expect(vm.espacios, isEmpty);
  });

  test('distingue sin conexión, no disponible, intervalo rechazado y sesión vencida', () async {
    final casos = <Object, EstadoEspacios>{
      Exception('sin red'): EstadoEspacios.error,
      const FuncionNoDisponible(): EstadoEspacios.noDisponible,
      const IntervaloRechazado(): EstadoEspacios.intervaloRechazado,
      const SesionVencida(): EstadoEspacios.sesionVencida,
    };
    for (final MapEntry(key: fallo, value: estado) in casos.entries) {
      final vm = _vm(_CatalogoFalso()..alPedir = (() async => throw fallo));
      _llenar(vm);
      await vm.cargarEspacios();
      expect(vm.estadoEspacios, estado);
    }
  });
}
