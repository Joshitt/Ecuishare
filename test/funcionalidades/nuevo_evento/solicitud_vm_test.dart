import 'dart:async';

import 'package:app/datos/modelos/area_asignada.dart';
import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/espacio_no_disponible.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/nueva_solicitud.dart';
import 'package:app/datos/modelos/recurso.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/datos/repositorios/repositorio_catalogo.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/nuevo_evento/nuevo_evento_vm.dart';
import 'package:app/funcionalidades/nuevo_evento/solicitud_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _SinEspacios implements RepositorioCatalogo {
  @override
  Future<List<Espacio>> espaciosDisponibles(DateTime recogida, DateTime devolucion) async => const [];
}

class _Recursos implements RepositorioRecursos {
  List<Recurso> lista = const [_silla, _camara];
  final intervalos = <(DateTime, DateTime)>[];

  @override
  Future<List<Recurso>> recursosDisponibles(DateTime recogida, DateTime devolucion) async {
    intervalos.add((recogida, devolucion));
    return lista;
  }
}

class _Registro implements RepositorioNuevaSolicitud {
  final enviadas = <(NuevaSolicitud, String)>[];
  Future<void> Function() responder = () async {};

  @override
  Future<void> registrar(NuevaSolicitud solicitud, {required String clave}) {
    enviadas.add((solicitud, clave));
    return responder();
  }

  final consultadas = <NuevaSolicitud>[];
  Future<List<List<AreaAsignada>>> Function() repartir = () async => const [
        [AreaAsignada(nombre: 'Logística', cantidad: 4)],
      ];

  @override
  Future<List<List<AreaAsignada>>> reparto(NuevaSolicitud solicitud) {
    consultadas.add(solicitud);
    return repartir();
  }
}

const _silla = Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 10);
const _camara = Recurso(id: 5, nombre: 'Cámara', categoriaId: 7, porCantidad: false, libres: 1);

const _logistica = AreaRecurso(id: 1, nombre: 'Logística', libres: 4);
const _sistemas = AreaRecurso(id: 2, nombre: 'Sistemas', libres: 6);

/// Un catálogo con dos tipos, dos áreas y dos categorías.
const _variado = [
  Recurso(
    id: 4,
    nombre: 'Silla plegable',
    categoriaId: 9,
    categoria: 'Mobiliario',
    tipo: TipoRecurso.material,
    porCantidad: true,
    libres: 10,
    caracteristicas: 'Metálica',
    numerosInventario: ['MOB-4', 'MOB-8'],
    areas: [_logistica, _sistemas],
  ),
  Recurso(
    id: 5,
    nombre: 'Cámara',
    categoriaId: 7,
    categoria: 'Audiovisual',
    porCantidad: false,
    libres: 1,
    numeroInventario: 'INV-5',
    caracteristicas: 'Sensor de 24 MP',
    areas: [_sistemas],
  ),
  Recurso(
    id: 6,
    nombre: 'Bocina',
    categoriaId: 7,
    categoria: 'Audiovisual',
    porCantidad: false,
    libres: 1,
    numeroInventario: 'INV-6',
    areas: [_logistica],
  ),
];

NuevoEventoVm _evento() => NuevoEventoVm(_SinEspacios(), reloj: () => DateTime(2026, 12, 7))
  ..cambiarNombre(' Encuentro ')
  ..cambiarObjetivo('Compartir proyectos')
  ..cambiarJustificacion('Fin de semestre')
  ..cambiarInicio(DateTime(2026, 12, 10, 10))
  ..cambiarFin(DateTime(2026, 12, 10, 12))
  ..cambiarRecogida(DateTime(2026, 12, 10, 9))
  ..cambiarDevolucion(DateTime(2026, 12, 10, 13))
  ..elegirEspacio(const Espacio(id: 1, nombre: 'Sala 01', categoriaId: 2));

void main() {
  late _Recursos recursos;
  late _Registro registro;
  late NuevoEventoVm evento;
  late SolicitudVm vm;

  setUp(() {
    recursos = _Recursos();
    registro = _Registro();
    evento = _evento();
    vm = SolicitudVm(evento, recursos, registro);
  });

  test('pide el catálogo entre la recogida y la devolución, y no deja pasar de las libres', () async {
    await vm.cargar();

    expect(recursos.intervalos, [(DateTime(2026, 12, 10, 9), DateTime(2026, 12, 10, 13))]);
    vm.cambiarCantidad(_silla, 99);
    expect(vm.cantidadDe(_silla), 10);
    vm.cambiarCantidad(_silla, -1);
    expect(vm.cantidadDe(_silla), 0);
    expect(vm.elegidos, isEmpty);
  });

  test('al volver a comprobar conserva lo elegido aunque ya no alcance, y no deja subirlo (RF-67)', () async {
    await vm.cargar();
    vm
      ..cambiarCantidad(_silla, 6)
      ..cambiarCantidad(_camara, 1);
    const pocas = Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 2);
    recursos.lista = const [pocas];

    await vm.cargar();

    expect(vm.elegidos.map((e) => (e.recurso.nombre, e.cantidad)), [('Silla', 6), ('Cámara', 1)]);
    // Lo que se quedó sin unidades sigue a la vista, para poder quitarlo.
    expect(vm.recursos.map((r) => (r.nombre, r.libres)), [('Silla', 2), ('Cámara', 0)]);
    vm.cambiarCantidad(pocas, 7);
    expect(vm.cantidadDe(pocas), 6);
    vm.cambiarCantidad(pocas, 5);
    expect(vm.cantidadDe(pocas), 5);
  });

  test('confirmar envía el evento una sola vez aunque se repita mientras viaja', () async {
    await vm.cargar();
    vm.cambiarCantidad(_silla, 4);
    final respuesta = Completer<void>();
    registro.responder = () => respuesta.future;

    final envio = vm.confirmar();
    await vm.confirmar();
    expect(vm.estadoEnvio, EstadoEnvio.enviando);
    respuesta.complete();
    await envio;

    expect(vm.estadoEnvio, EstadoEnvio.enviado);
    final (solicitud, clave) = registro.enviadas.single;
    expect((solicitud.nombre, solicitud.espacio.nombre), ('Encuentro', 'Sala 01'));
    expect(solicitud.elegidos.map((e) => (e.recurso.nombre, e.cantidad)), [('Silla', 4)]);
    expect(clave, matches(RegExp(r'^[A-Za-z0-9:_-]{8,100}$')));
  });

  test('sin respuesta se reintenta con la misma clave; si cambia lo pedido, con otra', () async {
    await vm.cargar();
    registro.responder = () async => throw Exception('sin red');

    await vm.confirmar();
    expect(vm.estadoEnvio, EstadoEnvio.error);
    await vm.confirmar();
    vm.cambiarCantidad(_silla, 1);
    await vm.confirmar();

    final claves = registro.enviadas.map((e) => e.$2).toList();
    expect(claves[1], claves[0]);
    expect(claves[2], isNot(claves[0]));
  });

  test('un rechazo deja su aviso, conserva lo elegido y el siguiente intento es nuevo', () async {
    await vm.cargar();
    vm.cambiarCantidad(_silla, 4);
    registro.responder = () async => throw const SolicitudRechazada('No hay unidades suficientes.');

    await vm.confirmar();

    expect((vm.estadoEnvio, vm.avisoRechazo), (EstadoEnvio.rechazado, 'No hay unidades suficientes.'));
    expect(vm.cantidadDe(_silla), 4);
    await vm.confirmar();
    expect(registro.enviadas[1].$2, isNot(registro.enviadas[0].$2));
  });

  group('por prioridad (RF-64)', () {
    const silla = Recurso(id: 4, nombre: 'Silla', categoriaId: 9, porCantidad: true, libres: 2, porPrioridad: 3);
    const camara = Recurso(id: 5, nombre: 'Cámara', categoriaId: 7, porCantidad: false, libres: 0, porPrioridad: 1);

    setUp(() async {
      recursos.lista = const [silla, camara];
      await vm.cargar();
    });

    /// Lo que cada renglón le dice al servidor; el primero es el espacio.
    List<Object?> marcas() =>
        [for (final renglon in registro.enviadas.last.$1.toJson()['renglones'] as List) (renglon as Map)['por_prioridad']];

    test('el "+" llega hasta las libres más las de prioridad', () {
      vm.cambiarCantidad(silla, 99);
      expect(vm.cantidadDe(silla), 5);
    });

    test('mientras alcancen las libres no pide desplazar a nadie', () async {
      vm.cambiarCantidad(silla, 2);
      expect(vm.quitaUnidades, isFalse);

      await vm.confirmar();

      expect(marcas(), [null, null]);
    });

    test('solo lo que pasa de las libres se envía por prioridad, también al consultar el reparto', () async {
      vm
        ..cambiarCantidad(silla, 3)
        ..cambiarCantidad(camara, 1);
      expect(vm.quitaUnidades, isTrue);

      await vm.cargarReparto();
      await vm.confirmar();

      expect(marcas(), [null, true, true]);
      final consultados = registro.consultadas.first.toJsonReparto()['renglones'] as List;
      expect(consultados.map((r) => (r as Map)['por_prioridad']), [null, true, true]);
    });

    test('el espacio elegido por prioridad también lo dice', () async {
      evento.elegirEspacio(const Espacio(id: 1, nombre: 'Sala 01', categoriaId: 2, porPrioridad: true));
      expect(vm.quitaUnidades, isTrue);

      await vm.confirmar();

      expect(marcas(), [true]);
    });
  });

  group('reparto por área (RF-39)', () {
    List<(String, int)> procedencia() =>
        [for (final area in vm.procedenciaDe(_silla)) (area.nombre, area.cantidad)];

    setUp(() async {
      await vm.cargar();
      vm.cambiarCantidad(_silla, 4);
    });

    test('pide el de lo elegido y no deja confirmar hasta tenerlo', () async {
      final respuesta = Completer<List<List<AreaAsignada>>>();
      registro.repartir = () => respuesta.future;

      final consulta = vm.cargarReparto();
      expect((vm.estadoReparto, vm.puedeConfirmar), (EstadoReparto.cargando, false));
      respuesta.complete(const [
        [AreaAsignada(nombre: 'Logística', cantidad: 3), AreaAsignada(nombre: 'Sistemas', cantidad: 1)],
      ]);
      await consulta;

      expect((vm.estadoReparto, vm.puedeConfirmar), (EstadoReparto.listo, true));
      expect(procedencia(), [('Logística', 3), ('Sistemas', 1)]);
      expect(registro.consultadas.single.elegidos.map((e) => (e.recurso.nombre, e.cantidad)), [('Silla', 4)]);
      expect(registro.enviadas, isEmpty);
    });

    test('si falla no deja confirmar y se puede reintentar', () async {
      final bien = registro.repartir;
      Future<void> falla(Object error, EstadoReparto estado) async {
        registro.repartir = () async => throw error;
        await vm.cargarReparto();
        expect((vm.estadoReparto, vm.puedeConfirmar), (estado, false));
      }

      await falla(Exception('sin red'), EstadoReparto.error);
      await falla(const FuncionNoDisponible(), EstadoReparto.noDisponible);
      await falla(const SesionVencida(), EstadoReparto.sesionVencida);
      await falla(const SolicitudRechazada('No hay unidades suficientes.'), EstadoReparto.rechazado);
      expect(vm.avisoReparto, 'No hay unidades suficientes.');

      registro.repartir = bien;
      await vm.cargarReparto();
      expect(procedencia(), [('Logística', 4)]);
    });

    test('al cambiar lo elegido se descarta, también la respuesta que venía en camino', () async {
      await vm.cargarReparto();
      vm.cambiarCantidad(_silla, 5);
      expect(procedencia(), isEmpty);
      expect(vm.puedeConfirmar, isFalse);

      final respuesta = Completer<List<List<AreaAsignada>>>();
      registro.repartir = () => respuesta.future;
      final consulta = vm.cargarReparto();
      vm.cambiarCantidad(_silla, 6);
      respuesta.complete(const [
        [AreaAsignada(nombre: 'Logística', cantidad: 5)],
      ]);
      await consulta;

      expect(procedencia(), isEmpty);
      expect(vm.puedeConfirmar, isFalse);
    });

    test('solo con el espacio también se consulta: puede haber dejado de estar libre', () async {
      vm.cambiarCantidad(_silla, 0);
      registro.repartir = () async => throw const EspacioNoDisponible();

      await vm.cargarReparto();

      expect((vm.estadoReparto, vm.puedeConfirmar), (EstadoReparto.espacioNoDisponible, false));
      expect(registro.consultadas.single.elegidos, isEmpty);
    });
  });

  group('cobertura parcial (RF-67)', () {
    Future<List<List<AreaAsignada>>> cubre(int sillas) async => [
          [AreaAsignada(nombre: 'Logística', cantidad: sillas)],
        ];

    setUp(() async {
      await vm.cargar();
      vm.cambiarCantidad(_silla, 5);
      registro.repartir = () => cubre(4);
      await vm.cargarReparto();
    });

    test('dice cuánto se cubre y al confirmar envía lo aceptado', () async {
      expect((vm.hayFaltante, vm.cubiertoDe(_silla)), (true, 4));

      await vm.confirmar();

      final enviada = registro.enviadas.single.$1.elegidos.single;
      expect((enviada.cantidad, enviada.aceptada), (5, 4));
    });

    test('sin faltante no se envía nada aceptado', () async {
      registro.repartir = () => cubre(5);
      await vm.cargarReparto();

      await vm.confirmar();

      expect(vm.hayFaltante, isFalse);
      expect(registro.enviadas.single.$1.elegidos.single.aceptada, isNull);
    });

    test('si al confirmar ya hay menos de lo aceptado, vuelve a pedir el reparto para decidir otra vez', () async {
      registro.responder = () async => throw const SolicitudRechazada('No hay unidades suficientes.');
      registro.repartir = () => cubre(3);

      await vm.confirmar();

      expect((vm.estadoEnvio, vm.cubiertoDe(_silla), vm.hayFaltante), (EstadoEnvio.rechazado, 3, true));
    });

    test('al elegir otro espacio se olvida el rechazo anterior y se consulta de nuevo', () async {
      registro.responder = () async => throw const SolicitudRechazada('No hay unidades suficientes.');
      await vm.confirmar();
      evento.elegirEspacio(const Espacio(id: 2, nombre: 'Sala 02', categoriaId: 2));

      await vm.revisarEspacio();

      expect((vm.estadoEnvio, vm.estadoReparto), (EstadoEnvio.listo, EstadoReparto.listo));
      expect(registro.consultadas.last.espacio.nombre, 'Sala 02');
      expect(vm.cantidadDe(_silla), 5);
    });
  });

  group('buscar y filtrar (RF-38.4)', () {
    List<String> visibles() => [for (final recurso in vm.recursosVisibles) recurso.nombre];

    setUp(() async {
      recursos.lista = _variado;
      await vm.cargar();
    });

    test('busca en el nombre y las características, sin distinguir mayúsculas ni acentos', () {
      vm.buscar('CAMARA');
      expect(visibles(), ['Cámara']);
      vm.buscar('metalica');
      expect(visibles(), ['Silla plegable']);
      vm.buscar('Sénsor de 24');
      expect(visibles(), ['Cámara']);
      vm.buscar('  ');
      expect(visibles(), ['Silla plegable', 'Cámara', 'Bocina']);
    });

    test('también encuentra por número de inventario, de una unidad o de un recurso por cantidad', () {
      vm.buscar('inv-6');
      expect(visibles(), ['Bocina']);
      vm.buscar('mob-8');
      expect(visibles(), ['Silla plegable']);
    });

    test('se cumple a la vez el tipo, el área, la categoría y el texto, sin perder lo elegido', () {
      vm.cambiarCantidad(_variado[0], 3);

      vm.elegirTipo(TipoRecurso.equipo);
      expect(visibles(), ['Cámara', 'Bocina']);
      vm.filtrarPorArea(1);
      expect(visibles(), ['Bocina']);
      // El recurso por cantidad aparece en cualquiera de sus áreas.
      vm.elegirTipo(null);
      expect(visibles(), ['Silla plegable', 'Bocina']);
      vm.filtrarPorCategoria(7);
      expect(visibles(), ['Bocina']);
      vm.buscar('silla');
      expect(visibles(), isEmpty);

      expect(vm.elegidos.map((e) => (e.recurso.nombre, e.cantidad)), [('Silla plegable', 3)]);
    });

    test('las áreas y categorías salen del catálogo, y "limpiar" quita solo esos dos filtros', () {
      expect(vm.areas, {1: 'Logística', 2: 'Sistemas'});
      expect(vm.categorias.values, ['Audiovisual', 'Mobiliario']);
      expect(vm.hayFiltros, isFalse);

      vm
        ..buscar('a')
        ..elegirTipo(TipoRecurso.equipo)
        ..filtrarPorArea(2)
        ..filtrarPorCategoria(7);
      expect(vm.hayFiltros, isTrue);
      vm.limpiarFiltros();

      expect((vm.areaId, vm.categoriaId, vm.hayFiltros), (null, null, false));
      expect((vm.busqueda, vm.tipo), ('a', TipoRecurso.equipo));
    });

    test('al volver a comprobar se quita el área o la categoría que ya no está', () async {
      vm
        ..filtrarPorArea(2)
        ..filtrarPorCategoria(7);
      recursos.lista = [_variado[2]];

      await vm.cargar();

      expect((vm.areaId, vm.categoriaId), (null, 7));
      expect(visibles(), ['Bocina']);
    });
  });
}
