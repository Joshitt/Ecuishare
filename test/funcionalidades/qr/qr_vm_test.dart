import 'dart:async';

import 'package:app/datos/modelos/codigo_no_valido.dart';
import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/qr_pendiente.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/solicitud_rechazada.dart';
import 'package:app/funcionalidades/qr/qr_vm.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter_test/flutter_test.dart';

import 'repositorio_qr_falso.dart';

void main() {
  late RepositorioQrFalso repo;
  late QrVm vm;

  setUp(() async {
    repo = RepositorioQrFalso();
    vm = QrVm(repo);
    await vm.cargar();
  });

  final sinRed = Exception('sin red');

  test('sin pendientes queda lista para escanear', () {
    expect(vm.estado, EstadoQr.escaneando);
    expect(vm.aviso, isNull);
  });

  test('un código vigente muestra lo que se va a recibir, sin registrar nada', () async {
    await vm.leer(codigo);

    expect(vm.estado, EstadoQr.revisando);
    expect(vm.entrega, same(entrega));
    expect(repo.aceptaciones, isEmpty);
  });

  test('un QR que no es de Ecuishare no se envía y el escaneo continúa', () async {
    await vm.leer('https://example.com');

    expect(repo.validados, isEmpty);
    expect(vm.estado, EstadoQr.escaneando);
    expect(vm.aviso, TextosApp.codigoNoValido);
  });

  test('un código vencido avisa y no se vuelve a enviar mientras siga frente a la cámara', () async {
    repo.fallo = const CodigoNoValido();

    await vm.leer(codigo);
    await vm.leer(codigo);

    expect(vm.estado, EstadoQr.escaneando);
    expect(vm.aviso, TextosApp.codigoNoValido);
    expect(repo.validados, [codigo]);

    repo.fallo = null;
    await vm.leer(otroCodigo);
    expect(vm.estado, EstadoQr.revisando);
    expect(vm.aviso, isNull);
  });

  test('un rechazo del servidor muestra su explicación', () async {
    repo.fallo = const SolicitudRechazada('La entrega está fuera de la ventana de recogida.');

    await vm.leer(codigo);

    expect(vm.aviso, 'La entrega está fuera de la ventana de recogida.');
    expect(repo.guardado, isNull);
  });

  test('un QR de devolución vigente muestra lo que se devuelve, sin registrar nada', () async {
    repo.respuesta = devolucion;

    await vm.leer(codigo);

    expect(vm.estado, EstadoQr.revisando);
    expect(vm.entrega, same(devolucion));
    expect(vm.aviso, isNull);
    expect(repo.guardado, isNull);
    expect(repo.aceptaciones, isEmpty);
  });

  test('mientras valida ignora las demás lecturas de la cámara', () async {
    repo.espera = Completer();

    final primera = vm.leer(codigo);
    await vm.leer(otroCodigo);
    repo.espera!.complete();
    await primera;

    expect(repo.validados, [codigo]);
  });

  test('sin red al escanear guarda el código, y al reintentar muestra la lista sin confirmarla', () async {
    repo.fallo = sinRed;
    await vm.leer(codigo);

    expect(vm.estado, EstadoQr.pendiente);
    expect((repo.guardado!.codigo, repo.guardado!.esAceptacion), (codigo, false));

    repo.fallo = null;
    await vm.reintentar();

    expect(vm.estado, EstadoQr.revisando);
    expect(repo.guardado, isNull);
    expect(repo.aceptaciones, isEmpty);
  });

  test('al confirmar guarda la operación antes de enviarla y la borra cuando se registra', () async {
    await vm.leer(codigo);

    await vm.confirmar();

    expect(vm.estado, EstadoQr.confirmada);
    final enviada = repo.aceptaciones.single;
    expect((enviada.codigo, enviada.confirmacion), (codigo, 'f1rm4'));
    expect(repo.guardadoAlAceptar!.clave, enviada.clave);
    expect(repo.guardado, isNull);
  });

  test('confirmar dos veces seguidas envía una sola', () async {
    await vm.leer(codigo);
    repo.espera = Completer();

    final primera = vm.confirmar();
    await vm.confirmar();
    repo.espera!.complete();
    await primera;

    expect(repo.aceptaciones, hasLength(1));
  });

  test('sin red al confirmar queda pendiente y el reintento repite la misma clave', () async {
    await vm.leer(codigo);
    repo.fallo = sinRed;
    await vm.confirmar();

    expect(vm.estado, EstadoQr.pendiente);
    expect(vm.faltaConfirmar, isTrue);

    await vm.reintentar();
    expect(vm.estado, EstadoQr.pendiente);

    repo.fallo = null;
    await vm.reintentar();

    expect(vm.estado, EstadoQr.confirmada);
    expect(repo.aceptaciones.map((a) => a.clave).toSet(), hasLength(1));
    expect(repo.aceptaciones, hasLength(3));
    expect(repo.guardado, isNull);
  });

  test('al abrir de nuevo la app envía la confirmación que quedó pendiente, con su clave', () async {
    repo.guardado = const QrPendiente(codigo: codigo, confirmacion: 'f1rm4', clave: 'app-clave-123');
    final nueva = QrVm(repo);

    await nueva.cargar();

    expect(nueva.estado, EstadoQr.confirmada);
    expect(repo.aceptaciones.single.clave, 'app-clave-123');
    expect(repo.validados, isEmpty);
  });

  test('una devolución sin red se envía al abrir de nuevo la app, con su clave y sin olvidar que era devolución', () async {
    repo.respuesta = devolucion;
    await vm.leer(codigo);
    repo.fallo = sinRed;
    await vm.confirmar();
    final clave = repo.guardado!.clave;
    repo.fallo = null;
    final nueva = QrVm(repo);

    await nueva.cargar();

    expect(nueva.estado, EstadoQr.confirmada);
    expect(nueva.devolucionRegistrada, isTrue);
    expect(repo.aceptaciones.map((a) => a.clave), [clave, clave]);
    expect(repo.guardado, isNull);
  });

  test('si el código venció mientras estaba pendiente, se descarta y se pide escanear otro', () async {
    await vm.leer(codigo);
    repo.fallo = sinRed;
    await vm.confirmar();
    repo.fallo = const CodigoNoValido();

    await vm.cargar(); // al volver a la app

    expect(vm.estado, EstadoQr.escaneando);
    expect(vm.aviso, TextosApp.codigoNoValido);
    expect(repo.guardado, isNull);
  });

  test('si el servidor no ofrece la función, queda pendiente y lo dice', () async {
    repo.fallo = const FuncionNoDisponible();

    await vm.leer(codigo);

    expect(vm.estado, EstadoQr.pendiente);
    expect(vm.sinServicio, isTrue);
  });

  test('descartar el pendiente permite escanear otro código', () async {
    repo.fallo = sinRed;
    await vm.leer(codigo);

    await vm.escanearOtro();

    expect(vm.estado, EstadoQr.escaneando);
    expect(repo.guardado, isNull);
  });

  test('si el teléfono no puede guardar el pendiente, igual se puede reintentar', () async {
    await vm.leer(codigo);
    repo
      ..falloAlGuardar = true
      ..fallo = sinRed;

    await vm.confirmar();

    expect(vm.estado, EstadoQr.pendiente);
    repo.fallo = null;
    await vm.reintentar();
    expect(vm.estado, EstadoQr.confirmada);
  });

  test('con la sesión vencida pide volver a entrar', () async {
    repo.fallo = const SesionVencida();

    await vm.leer(codigo);

    expect(vm.estado, EstadoQr.sesionVencida);
  });

  test('si la pantalla ya se cerró (cierre de sesión), un fallo tardío no guarda nada', () async {
    repo.espera = Completer();
    repo.fallo = sinRed;
    final lectura = vm.leer(codigo);

    vm.dispose();
    repo.espera!.complete();
    await lectura;

    expect(repo.guardado, isNull);
  });
}
