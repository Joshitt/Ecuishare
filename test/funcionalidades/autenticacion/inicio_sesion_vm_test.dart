import 'dart:async';

import 'package:app/datos/modelos/credenciales_incorrectas.dart';
import 'package:app/datos/modelos/cuenta_no_activa.dart';
import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/funcionalidades/autenticacion/inicio_sesion_vm.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepositorioFalso implements RepositorioAutenticacion {
  _RepositorioFalso({this.fallo});

  /// Si no es `null`, el inicio de sesión falla con este error.
  final Exception? fallo;
  String? correoRecibido;
  String? contrasenaRecibida;

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion?> recuperarSesion() async => null;

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) async {
    correoRecibido = correo;
    contrasenaRecibida = contrasena;
    final error = fallo;
    if (error != null) throw error;
    return const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');
  }
}

/// Repositorio que responde cuando la prueba lo decide, para ver el estado "cargando".
class _RepositorioPendiente implements RepositorioAutenticacion {
  late Completer<Sesion> respuesta;

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion?> recuperarSesion() async => null;

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) {
    respuesta = Completer<Sesion>();
    return respuesta.future;
  }
}

void main() {
  test('solo se puede enviar con correo de formato válido y contraseña escrita', () {
    final vm = InicioSesionVm(_RepositorioFalso());
    expect(vm.puedeEnviar, isFalse); // vacío

    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    expect(vm.puedeEnviar, isFalse); // sin contraseña

    vm.cambiarContrasena('12345678');
    expect(vm.puedeEnviar, isTrue);

    vm.cambiarCorreo('usuario-sin-arroba');
    expect(vm.puedeEnviar, isFalse); // correo inválido

    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('');
    expect(vm.puedeEnviar, isFalse); // contraseña borrada
  });

  test('con credenciales correctas queda con la sesión y expone el nombre', () async {
    final repositorio = _RepositorioFalso();
    final vm = InicioSesionVm(repositorio);
    expect(vm.sesion, isNull);

    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');
    await vm.enviar();

    expect(repositorio.correoRecibido, 'usuario@alfa.ecuishare-demo.test');
    expect(repositorio.contrasenaRecibida, '12345678');
    expect(vm.sesion?.nombre, 'Usuario');
  });

  // RF-04: un solo mensaje, sin decir si falló el correo, el dominio o la contraseña.
  test('con credenciales incorrectas muestra el mensaje genérico y no abre sesión', () async {
    final vm = InicioSesionVm(_RepositorioFalso(fallo: const CredencialesIncorrectas()));
    expect(vm.mensajeError, isNull);

    vm.cambiarCorreo('nadie@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('incorrecta1');
    await vm.enviar();

    expect(vm.mensajeError, TextosApp.credencialesIncorrectas);
    expect(vm.sesion, isNull);
  });

  test('con cuenta pendiente muestra el mensaje del servidor y no abre sesión', () async {
    const mensaje = 'Tu cuenta está en revisión: el administrador de tu institución debe asignarte tu nivel. Te avisaremos cuando esté lista.';
    final vm = InicioSesionVm(_RepositorioFalso(fallo: const CuentaNoActiva(mensaje)));
    vm.cambiarCorreo('pendiente@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');

    await vm.enviar();

    expect(vm.mensajeError, mensaje);
    expect(vm.sesion, isNull);
    expect(vm.cargando, isFalse);
  });

  testWidgets('con 429 sin Retry-After el bloqueo dura un minuto', (tester) async {
    final vm = InicioSesionVm(_RepositorioFalso(fallo: const DemasiadosIntentos()));
    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');

    await vm.enviar();
    expect(vm.puedeEnviar, isFalse);

    await tester.pump(const Duration(seconds: 59));
    expect(vm.puedeEnviar, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(vm.puedeEnviar, isTrue);
  });

  test('si no hay red muestra el mensaje de conexión, no abre sesión y libera la pantalla', () async {
    final vm = InicioSesionVm(_RepositorioFalso(fallo: TimeoutException('sin respuesta del servidor')));
    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');

    await vm.enviar();

    expect(vm.mensajeError, TextosApp.errorConexion);
    expect(vm.sesion, isNull);
    expect(vm.cargando, isFalse);
  });

  // `testWidgets` solo se usa por su reloj falso: `pump(duración)` adelanta el tiempo sin esperar.
  testWidgets('con 429 muestra el aviso y no deja enviar hasta que pasa el tiempo del servidor', (tester) async {
    final vm = InicioSesionVm(_RepositorioFalso(fallo: const DemasiadosIntentos(espera: Duration(seconds: 47))));
    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');
    expect(vm.puedeEnviar, isTrue);

    await vm.enviar();

    expect(vm.mensajeError, TextosApp.demasiadosIntentos);
    expect(vm.sesion, isNull);
    expect(vm.puedeEnviar, isFalse);

    await tester.pump(const Duration(seconds: 46));
    expect(vm.puedeEnviar, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(vm.puedeEnviar, isTrue);
  });

  test('mientras envía está cargando y al reintentar se borra el error anterior', () async {
    final repositorio = _RepositorioPendiente();
    final vm = InicioSesionVm(repositorio);
    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');
    expect(vm.cargando, isFalse);

    // Primer intento: falla y deja el mensaje.
    final primero = vm.enviar();
    expect(vm.cargando, isTrue);
    repositorio.respuesta.completeError(const CredencialesIncorrectas());
    await primero;
    expect(vm.cargando, isFalse);
    expect(vm.mensajeError, TextosApp.credencialesIncorrectas);

    // Segundo intento: mientras espera, ya no se ve el error anterior.
    final segundo = vm.enviar();
    expect(vm.cargando, isTrue);
    expect(vm.mensajeError, isNull);
    repositorio.respuesta.complete(const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r'));
    await segundo;
    expect(vm.cargando, isFalse);
  });

  test('mientras carga no se puede volver a enviar', () async {
    final repositorio = _RepositorioPendiente();
    final vm = InicioSesionVm(repositorio);
    vm.cambiarCorreo('usuario@alfa.ecuishare-demo.test');
    vm.cambiarContrasena('12345678');

    final envio = vm.enviar();
    expect(vm.puedeEnviar, isFalse);

    repositorio.respuesta.completeError(const CredencialesIncorrectas());
    await envio;
    expect(vm.puedeEnviar, isTrue);
  });
}
