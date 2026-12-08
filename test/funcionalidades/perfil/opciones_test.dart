import 'package:app/datos/modelos/ayuda.dart';
import 'package:app/datos/modelos/contrasena_actual_incorrecta.dart';
import 'package:app/datos/modelos/perfil.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/funcionalidades/perfil/ayuda_vm.dart';
import 'package:app/funcionalidades/perfil/informacion_personal_vm.dart';
import 'package:app/funcionalidades/perfil/seguridad_vm.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_ayuda.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_informacion_personal.dart';
import 'package:app/funcionalidades/perfil/vistas/pagina_seguridad.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Datos implements RepositorioDatosPersonales {
  final guardados = <String>[];
  bool falla = false;

  @override
  Future<Perfil> miPerfil() async =>
      const Perfil(nombre: 'Ana', apellidos: 'Ruiz', correo: 'ana@correo.com', telefono: '5500000000');

  @override
  Future<Perfil> guardarTelefono(String telefono) async {
    if (falla) throw Exception('sin red');
    guardados.add(telefono);
    return Perfil(nombre: 'Ana', apellidos: 'Ruiz', correo: 'ana@correo.com', telefono: telefono);
  }
}

class _Contrasena implements RepositorioContrasena {
  _Contrasena([this.fallo]);

  final Exception? fallo;
  final cambios = <(String, String)>[];

  @override
  Future<void> cambiarContrasena({required String actual, required String nueva}) async {
    if (fallo != null) throw fallo!;
    cambios.add((actual, nueva));
  }
}

class _Ayuda implements RepositorioAyuda {
  int fallos = 0;

  @override
  Future<Ayuda> ayuda() async {
    if (fallos-- > 0) throw Exception('sin red');
    return const Ayuda(
      preguntas: [Pregunta(pregunta: '¿Puedo cancelar?', respuesta: 'Sí, desde el detalle.')],
      contactos: [Contacto(nombre: 'Marta Díaz', correo: 'marta@correo.com')],
    );
  }
}

Future<void> _abrir<T extends ChangeNotifier>(WidgetTester tester, T vm, Widget pagina) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(500, 1000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: TemaApp.claro,
    home: ChangeNotifierProvider<T>(create: (_) => vm, child: pagina),
  ));
  await tester.pumpAndSettle();
}

bool _activo(WidgetTester tester, String boton) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, boton)).onPressed != null;

void main() {
  testWidgets('Información personal muestra los datos y solo deja guardar un teléfono cambiado', (tester) async {
    final datos = _Datos();
    await _abrir(tester, InformacionPersonalVm(datos), const PaginaInformacionPersonal());

    expect(find.text('Ana Ruiz'), findsOneWidget);
    expect(find.text('ana@correo.com'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget); // solo el teléfono se edita (RF-07)
    expect(_activo(tester, TextosApp.guardar), isFalse);

    await tester.enterText(find.byType(TextFormField), '5512345678');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.guardar));
    await tester.pumpAndSettle();

    expect(datos.guardados, ['5512345678']);
    expect(find.text(TextosApp.telefonoGuardado), findsOneWidget);
    expect(_activo(tester, TextosApp.guardar), isFalse);
  });

  testWidgets('si el teléfono no se puede guardar avisa y conserva lo escrito', (tester) async {
    await _abrir(tester, InformacionPersonalVm(_Datos()..falla = true), const PaginaInformacionPersonal());

    await tester.enterText(find.byType(TextFormField), '5599999999');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.guardar));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.errorConexion), findsOneWidget);
    expect(find.text('5599999999'), findsOneWidget);
    expect(_activo(tester, TextosApp.guardar), isTrue);
  });

  Future<void> escribir(WidgetTester tester, String actual, String nueva, String repetida) async {
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), actual);
    await tester.enterText(campos.at(1), nueva);
    await tester.enterText(campos.at(2), repetida);
    await tester.pump();
  }

  testWidgets('cambiar la contraseña exige una nueva válida y repetida, y confirma el cambio', (tester) async {
    final repositorio = _Contrasena();
    await _abrir(tester, SeguridadVm(repositorio), const PaginaSeguridad());

    await escribir(tester, 'vieja-1234', 'corta1', 'corta1');
    expect(_activo(tester, TextosApp.cambiarContrasena), isFalse);
    await escribir(tester, 'vieja-1234', 'nueva-5678', 'otra-5678');
    expect(_activo(tester, TextosApp.cambiarContrasena), isFalse);
    expect(find.text(TextosApp.errorConfirmacion), findsOneWidget);

    await escribir(tester, 'vieja-1234', 'nueva-5678', 'nueva-5678');
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.cambiarContrasena));
    await tester.pumpAndSettle();

    expect(repositorio.cambios, [('vieja-1234', 'nueva-5678')]);
    expect(find.text(TextosApp.contrasenaActualizada), findsOneWidget);
  });

  testWidgets('con la contraseña actual equivocada lo dice bajo ese campo', (tester) async {
    await _abrir(tester, SeguridadVm(_Contrasena(const ContrasenaActualIncorrecta())), const PaginaSeguridad());

    await escribir(tester, 'mala-1234', 'nueva-5678', 'nueva-5678');
    await tester.tap(find.widgetWithText(FilledButton, TextosApp.cambiarContrasena));
    await tester.pumpAndSettle();

    expect(find.text(TextosApp.errorContrasenaActual), findsOneWidget);
    expect(find.text(TextosApp.contrasenaActualizada), findsNothing);
  });

  testWidgets('Ayuda despliega las respuestas y deja copiar el correo de soporte', (tester) async {
    final copiado = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (llamada) async {
      if (llamada.method == 'Clipboard.setData') copiado.add((llamada.arguments as Map)['text'] as String);
      return null;
    });
    await _abrir(tester, AyudaVm(_Ayuda()), const PaginaAyuda());

    expect(find.text('Sí, desde el detalle.'), findsNothing);
    await tester.tap(find.text('¿Puedo cancelar?'));
    await tester.pumpAndSettle();
    expect(find.text('Sí, desde el detalle.'), findsOneWidget);

    expect(find.text('Marta Díaz'), findsOneWidget);
    await tester.tap(find.byTooltip(TextosApp.copiarCorreo));
    await tester.pumpAndSettle();
    expect(copiado, ['marta@correo.com']);
    expect(find.text(TextosApp.correoCopiado), findsOneWidget);
  });

  testWidgets('si la ayuda no carga hay Reintentar', (tester) async {
    await _abrir(tester, AyudaVm(_Ayuda()..fallos = 1), const PaginaAyuda());

    await tester.tap(find.text(TextosApp.reintentar));
    await tester.pumpAndSettle();

    expect(find.text('¿Puedo cancelar?'), findsOneWidget);
  });
}
