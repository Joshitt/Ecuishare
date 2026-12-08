import 'package:app/datos/modelos/ayuda.dart';
import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/perfil.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_avisos.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_ayuda.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_informacion_personal.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_seguridad.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Autenticacion implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async => const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => const [];
}

class _SinAvisos implements RepositorioAvisos {
  @override
  Future<Bandeja> avisos() async => (avisos: const <Never>[], sinLeer: 0);

  @override
  dynamic noSuchMethod(Invocation invocacion) => super.noSuchMethod(invocacion);
}

class _Cuenta implements RepositorioDatosPersonales, RepositorioContrasena, RepositorioAyuda {
  @override
  Future<Perfil> miPerfil() async => const Perfil(nombre: 'Ana', apellidos: 'Ruiz', correo: 'ana@correo.com');

  @override
  Future<Perfil> guardarTelefono(String telefono) => miPerfil();

  @override
  Future<void> cambiarContrasena({required String actual, required String nueva}) async {}

  @override
  Future<Ayuda> ayuda() async => const Ayuda(preguntas: [], contactos: []);
}

void main() {
  testWidgets('desde Perfil se abren las tres pantallas y se vuelve a Perfil', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(600, 1000);
    addTearDown(tester.view.reset);
    final cuenta = _Cuenta();
    await tester.pumpWidget(MaterialApp.router(
      theme: TemaApp.claro,
      routerConfig: crearEnrutador(
        autenticacion: _Autenticacion(),
        eventos: _SinEventos(),
        avisos: _SinAvisos(),
        perfil: cuenta,
        datosPersonales: cuenta,
        contrasena: cuenta,
        ayuda: cuenta,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, TextosApp.perfil));
    await tester.pumpAndSettle();

    for (final (opcion, pagina) in [
      (TextosApp.informacionPersonal, PaginaInformacionPersonal),
      (TextosApp.seguridad, PaginaSeguridad),
      (TextosApp.ayudaSoporte, PaginaAyuda),
    ]) {
      await tester.tap(find.widgetWithText(InkWell, opcion));
      await tester.pumpAndSettle();
      expect(find.byType(pagina), findsOneWidget, reason: opcion);
      await tester.tap(find.byTooltip(TextosApp.volver));
      await tester.pumpAndSettle();
      expect(find.byType(pagina), findsNothing, reason: opcion);
    }
  });
}
