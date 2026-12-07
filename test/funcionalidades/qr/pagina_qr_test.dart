import 'package:app/datos/modelos/codigo_no_valido.dart';
import 'package:app/funcionalidades/qr/qr_vm.dart';
import 'package:app/funcionalidades/qr/vistas/pagina_qr.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'camara_falsa.dart';
import 'repositorio_qr_falso.dart';

void main() {
  late RepositorioQrFalso repo;
  late List<CamaraFalsa> camaras;
  late int ajustesAbiertos;

  setUp(() {
    repo = RepositorioQrFalso();
    camaras = [];
    ajustesAbiertos = 0;
  });

  Future<void> dibujar(WidgetTester tester, {bool sinPermiso = false, bool? linterna, bool visible = true}) async {
    // Tamaño de teléfono: el visor es cuadrado y en la pantalla de prueba (apaisada) taparía el resto.
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: TemaApp.claro,
      home: TickerMode(
        enabled: visible,
        child: ChangeNotifierProvider(
          create: (_) => QrVm(repo),
          child: PaginaQr(
            crearCamara: () {
              final camara = CamaraFalsa(sinPermiso: sinPermiso, linterna: linterna);
              camaras.add(camara);
              return camara;
            },
            abrirAjustes: () async => ajustesAbiertos++,
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> leer(WidgetTester tester, [String leido = codigo]) async {
    camaras.last.leer(leido);
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.ensureVisible(find.text(texto));
    await tester.tap(find.text(texto));
    await tester.pumpAndSettle();
  }

  Future<void> cambiarCicloDeVida(WidgetTester tester, List<AppLifecycleState> estados) async {
    for (final estado in estados) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('muestra el visor con su indicación, sin linterna si el teléfono no tiene', (tester) async {
    await dibujar(tester);

    expect(find.text(TextosApp.escanearQr), findsOneWidget);
    expect(find.text(TextosApp.colocaElQr), findsOneWidget);
    expect(find.text(TextosApp.apuntaAlQr), findsOneWidget);
    expect(find.byTooltip(TextosApp.linterna), findsNothing);
  });

  testWidgets('con linterna, el botón la enciende', (tester) async {
    await dibujar(tester, linterna: false);

    await tester.tap(find.byTooltip(TextosApp.linterna));
    await tester.pumpAndSettle();

    expect(camaras.single.linterna, isTrue);
  });

  testWidgets('sin permiso de cámara lo explica y abre los ajustes', (tester) async {
    await dibujar(tester, sinPermiso: true);

    expect(find.text(TextosApp.sinPermisoCamara), findsOneWidget);
    expect(find.text(TextosApp.colocaElQr), findsNothing);
    await tocar(tester, TextosApp.abrirAjustes);
    expect(ajustesAbiertos, 1);
  });

  testWidgets('al escanear muestra lo que se recibe y marca lo excluido con su motivo', (tester) async {
    await dibujar(tester);

    await leer(tester);

    expect(find.text('Proyector'), findsOneWidget);
    expect(find.text(TextosApp.recibes(2)), findsOneWidget);
    expect(find.text(TextosApp.excluido), findsOneWidget);
    expect(find.text(TextosApp.noSeEntregan(1)), findsOneWidget);
    expect(find.text(TextosApp.motivoExclusion('Sin cable')), findsOneWidget);
    expect(find.text('Mesa'), findsOneWidget);
    expect(find.text(TextosApp.confirmarRecepcion), findsOneWidget);
    expect(camaras.single.cerrada, isTrue);
  });

  testWidgets('al confirmar avisa que quedó registrada', (tester) async {
    await dibujar(tester);
    await leer(tester);

    await tocar(tester, TextosApp.confirmarRecepcion);

    expect(find.text(TextosApp.recepcionRegistrada), findsOneWidget);
    expect(find.text(TextosApp.yaEnPrestamo), findsOneWidget);
    await tocar(tester, TextosApp.escanearOtro);
    expect(find.text(TextosApp.colocaElQr), findsOneWidget);
  });

  testWidgets('al escanear una devolución muestra lo que se devuelve, con su condición y nota', (tester) async {
    repo.respuesta = devolucion;
    await dibujar(tester);

    await leer(tester);

    expect(find.text(TextosApp.revisaLoQueDevuelves), findsOneWidget);
    expect(find.text('Proyector'), findsOneWidget);
    expect(find.text(TextosApp.cantidadUnidades(2)), findsOneWidget);
    expect(find.text(TextosApp.condicionBien), findsOneWidget);
    expect(find.text('Bocina'), findsOneWidget);
    expect(find.text(TextosApp.condicionDanado), findsOneWidget);
    expect(find.text(TextosApp.notaDevolucion('Golpe en la tapa')), findsOneWidget);
    expect(find.text('Mesa'), findsOneWidget);
    expect(find.text(TextosApp.condicionNoDevuelto), findsOneWidget);
    expect(find.text(TextosApp.notaDevolucion('Siguen en el aula')), findsOneWidget);
    expect(find.text(TextosApp.confirmarDevolucion), findsOneWidget);
    expect(find.text(TextosApp.confirmarRecepcion), findsNothing);
  });

  testWidgets('al confirmar una devolución avisa que quedó registrada, aun si hubo que reintentar', (tester) async {
    repo.respuesta = devolucion;
    await dibujar(tester);
    await leer(tester);
    repo.fallo = Exception('sin red');
    await tocar(tester, TextosApp.confirmarDevolucion);
    expect(find.text(TextosApp.confirmacionPendiente), findsOneWidget);

    repo.fallo = null;
    await tocar(tester, TextosApp.reintentar);

    expect(find.text(TextosApp.devolucionRegistrada), findsOneWidget);
    expect(find.text(TextosApp.yaNoEnPrestamo), findsOneWidget);
    expect(find.text(TextosApp.recepcionRegistrada), findsNothing);
    expect(repo.aceptaciones.map((a) => a.clave).toSet(), hasLength(1));
  });

  testWidgets('un código no válido avisa y la cámara sigue escaneando', (tester) async {
    repo.fallo = const CodigoNoValido();
    await dibujar(tester);

    await leer(tester);

    expect(find.text(TextosApp.codigoNoValido), findsOneWidget);
    expect(find.text(TextosApp.colocaElQr), findsOneWidget);
    expect(camaras.single.cerrada, isFalse);
  });

  testWidgets('sin red queda pendiente y "Reintentar" la registra', (tester) async {
    await dibujar(tester);
    await leer(tester);
    repo.fallo = Exception('sin red');
    await tocar(tester, TextosApp.confirmarRecepcion);

    expect(find.text(TextosApp.pendienteDeEnviar), findsOneWidget);
    expect(find.text(TextosApp.confirmacionPendiente), findsOneWidget);
    expect(find.textContaining(codigo), findsNothing);

    repo.fallo = null;
    await tocar(tester, TextosApp.reintentar);

    expect(find.text(TextosApp.recepcionRegistrada), findsOneWidget);
  });

  testWidgets('al volver a la app reintenta lo pendiente', (tester) async {
    repo.fallo = Exception('sin red');
    await dibujar(tester);
    await leer(tester);
    expect(find.text(TextosApp.lecturaPendiente), findsOneWidget);

    repo.fallo = null;
    await cambiarCicloDeVida(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);

    expect(find.text(TextosApp.confirmarRecepcion), findsOneWidget);
  });

  testWidgets('la cámara se apaga con la app oculta y se abre otra al regresar', (tester) async {
    await dibujar(tester);

    await cambiarCicloDeVida(tester, [AppLifecycleState.inactive]); // p. ej. el diálogo del permiso
    expect(camaras.single.cerrada, isFalse);

    await cambiarCicloDeVida(tester, [AppLifecycleState.hidden]);
    expect(camaras.single.cerrada, isTrue);

    await cambiarCicloDeVida(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(camaras, hasLength(2));
    expect(camaras.last.cerrada, isFalse);
  });

  testWidgets('si la pestaña no está a la vista no abre la cámara', (tester) async {
    await dibujar(tester, visible: false);

    expect(camaras, isEmpty);
  });
}
