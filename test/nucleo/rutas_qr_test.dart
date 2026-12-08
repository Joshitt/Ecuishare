import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/funcionalidades/qr/vistas/pagina_qr.dart';
import 'package:app/nucleo/rutas.dart';
import 'package:app/nucleo/tema/tema.dart';
import 'package:app/nucleo/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../funcionalidades/qr/camara_falsa.dart';
import '../funcionalidades/qr/repositorio_qr_falso.dart';

class _RepositorioFalso implements RepositorioAutenticacion {
  @override
  Future<Sesion?> recuperarSesion() async =>
      const Sesion(nombre: 'Usuario', tokenAcceso: 'a', tokenRenovacion: 'r');

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

class _SinEventos implements RepositorioEventos {
  @override
  Future<List<Evento>> misEventos() async => [];
}

void main() {
  testWidgets('QR es la segunda pestaña y la cámara solo está activa mientras se ve', (tester) async {
    final camaras = <CamaraFalsa>[];
    await tester.pumpWidget(MaterialApp.router(
      theme: TemaApp.claro,
      routerConfig: crearEnrutador(
        autenticacion: _RepositorioFalso(),
        eventos: _SinEventos(),
        qr: RepositorioQrFalso(),
        crearCamara: () {
          final camara = CamaraFalsa();
          camaras.add(camara);
          return camara;
        },
      ),
    ));
    await tester.pumpAndSettle();
    Future<void> irA(String pestana) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(pestana)));
      await tester.pumpAndSettle();
    }

    final barra = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      barra.destinations.map((d) => (d as NavigationDestination).label),
      [TextosApp.misEventos, TextosApp.qr, TextosApp.perfil],
    );
    expect(camaras, isEmpty);

    await irA(TextosApp.qr);
    expect(find.byType(PaginaQr), findsOneWidget);
    expect(camaras.single.cerrada, isFalse);

    await irA(TextosApp.perfil);
    expect(camaras.single.cerrada, isTrue);

    await irA(TextosApp.qr);
    expect(camaras, hasLength(2));
    expect(camaras.last.cerrada, isFalse);
  });
}
