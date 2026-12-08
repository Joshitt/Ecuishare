import 'dart:async';

import 'package:app/datos/modelos/correo_repetido.dart';
import 'package:app/datos/modelos/datos_registro.dart';
import 'package:app/datos/modelos/demasiados_intentos.dart';
import 'package:app/datos/modelos/dominio_no_autorizado.dart';
import 'package:app/datos/modelos/institucion_sin_servicio.dart';
import 'package:app/datos/repositorios/repositorio_registro.dart';
import 'package:app/funcionalidades/autenticacion/crear_cuenta_vm.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepositorioFalso implements RepositorioRegistro {
  _RepositorioFalso({this.alRegistrar});

  final Future<void> Function()? alRegistrar;
  DatosRegistro? recibidos;

  @override
  Future<void> registrar(DatosRegistro datos) async {
    recibidos = datos;
    await alRegistrar?.call();
  }
}

CrearCuentaVm _completo([RepositorioRegistro? repositorio]) => CrearCuentaVm(repositorio ?? _RepositorioFalso())
  ..cambiarNombre('Ana')
  ..cambiarApellidos('López')
  ..cambiarCorreo('ana@alfa.ecuishare-demo.test')
  ..cambiarContrasena('abcd1234')
  ..cambiarConfirmacion('abcd1234')
  ..aceptarTerminos(true);

void main() {
  // El teléfono es opcional: `_completo` no lo escribe.
  test('con todo válido y la casilla marcada se puede enviar', () {
    expect(_completo().puedeEnviar, isTrue);
  });

  group('no se puede enviar', () {
    final casos = <String, void Function(CrearCuentaVm)>{
      'sin nombre': (vm) => vm.cambiarNombre('   '),
      'sin apellidos': (vm) => vm.cambiarApellidos(''),
      'con correo sin formato': (vm) => vm.cambiarCorreo('ana-sin-arroba'),
      'con contraseña de 7': (vm) => vm
        ..cambiarContrasena('abc1234')
        ..cambiarConfirmacion('abc1234'),
      'con contraseña sin número': (vm) => vm
        ..cambiarContrasena('abcdefgh')
        ..cambiarConfirmacion('abcdefgh'),
      'con contraseña sin letra': (vm) => vm
        ..cambiarContrasena('12345678')
        ..cambiarConfirmacion('12345678'),
      'con contraseña de 21': (vm) => vm
        ..cambiarContrasena('abcd12345678901234567')
        ..cambiarConfirmacion('abcd12345678901234567'),
      'con contraseñas distintas': (vm) => vm.cambiarConfirmacion('abcd1235'),
      'sin marcar la casilla': (vm) => vm.aceptarTerminos(false),
    };

    casos.forEach((caso, estropear) {
      test(caso, () {
        final vm = _completo();
        estropear(vm);
        expect(vm.puedeEnviar, isFalse);
      });
    });
  });

  test('cada error aparece al salir del campo, no mientras se escribe', () {
    final vm = CrearCuentaVm(_RepositorioFalso());
    final casos = <CampoRegistro, (void Function(), String)>{
      CampoRegistro.nombre: (() => vm.cambiarNombre(''), TextosApp.errorNombre),
      CampoRegistro.apellidos: (() => vm.cambiarApellidos(''), TextosApp.errorNombre),
      CampoRegistro.correo: (() => vm.cambiarCorreo('ana-sin-arroba'), TextosApp.errorCorreo),
      CampoRegistro.contrasena: (() => vm.cambiarContrasena('abc'), TextosApp.errorContrasena),
    };

    casos.forEach((campo, caso) {
      final (escribir, error) = caso;
      escribir();
      expect(vm.errorDe(campo), isNull, reason: '$campo antes de salir');
      vm.salirDe(campo);
      expect(vm.errorDe(campo), error, reason: '$campo al salir');
    });

    // Al volver a escribir se oculta hasta salir de nuevo.
    vm.cambiarCorreo('ana@alfa.ecuishare-demo.test');
    expect(vm.errorDe(CampoRegistro.correo), isNull);
    vm.salirDe(CampoRegistro.correo);
    expect(vm.errorDe(CampoRegistro.correo), isNull);
  });

  test('el error de la confirmación se actualiza al escribir', () {
    final vm = CrearCuentaVm(_RepositorioFalso())..cambiarContrasena('abcd1234');

    vm.cambiarConfirmacion('abcd');
    expect(vm.errorDe(CampoRegistro.confirmacion), TextosApp.errorConfirmacion);

    vm.cambiarConfirmacion('abcd1234');
    expect(vm.errorDe(CampoRegistro.confirmacion), isNull);

    vm.cambiarContrasena('abcd12345');
    expect(vm.errorDe(CampoRegistro.confirmacion), TextosApp.errorConfirmacion);
  });

  test('al enviar entrega los datos, carga mientras espera y marca la cuenta como creada', () async {
    final respuesta = Completer<void>();
    final repositorio = _RepositorioFalso(alRegistrar: () => respuesta.future);
    final vm = _completo(repositorio)..cambiarTelefono(' 7221234567 ');

    final envio = vm.enviar();
    expect(vm.cargando, isTrue);
    expect(vm.puedeEnviar, isFalse); // sin doble envío
    expect(vm.creada, isFalse);

    respuesta.complete();
    await envio;

    expect(vm.creada, isTrue);
    expect(vm.cargando, isFalse);
    final datos = repositorio.recibidos!;
    expect((datos.nombre, datos.apellidos, datos.correo), ('Ana', 'López', 'ana@alfa.ecuishare-demo.test'));
    expect((datos.contrasena, datos.telefono), ('abcd1234', '7221234567'));
  });

  group('rechazo que se muestra en el correo', () {
    const casos = <String, (Exception, String, bool)>{
      'dominio no autorizado': (DominioNoAutorizado(), TextosApp.correoNoDeInstitucion, false),
      'correo repetido': (CorreoRepetido(), TextosApp.correoYaRegistrado, true),
    };

    casos.forEach((caso, esperado) {
      final (fallo, mensaje, repetido) = esperado;
      test(caso, () async {
        final vm = _completo(_RepositorioFalso(alRegistrar: () async => throw fallo));

        await vm.enviar();

        expect(vm.errorDe(CampoRegistro.correo), mensaje);
        expect(vm.correoRepetido, repetido);
        expect(vm.aviso, isNull);
        expect(vm.creada, isFalse);
        expect(vm.puedeEnviar, isFalse);

        vm.cambiarCorreo('otra@alfa.ecuishare-demo.test');
        expect(vm.errorDe(CampoRegistro.correo), isNull);
        expect(vm.correoRepetido, isFalse);
        expect(vm.puedeEnviar, isTrue);
      });
    });
  });

  group('fallo que se muestra como aviso', () {
    final casos = <String, (Exception, String)>{
      'demasiados intentos': (const DemasiadosIntentos(), TextosApp.demasiadosIntentos),
      'institución sin servicio': (const InstitucionSinServicio('Sin servicio'), 'Sin servicio'),
      'sin red': (TimeoutException('sin respuesta'), TextosApp.errorConexion),
    };

    casos.forEach((caso, esperado) {
      final (fallo, mensaje) = esperado;
      test(caso, () async {
        final vm = _completo(_RepositorioFalso(alRegistrar: () async => throw fallo));

        await vm.enviar();

        expect(vm.aviso, mensaje);
        expect(vm.creada, isFalse);
        expect(vm.cargando, isFalse);
        expect(vm.puedeEnviar, isTrue); // se puede reintentar
      });
    });
  });
}
