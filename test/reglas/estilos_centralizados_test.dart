import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Vigila las reglas de la metodología: los colores, iconos y estilos de texto
/// solo se definen en `lib/nucleo/`, y las pantallas no hablan HTTP directo.
///
/// Si esta prueba falla, mueve el valor a su archivo central
/// (colores.dart, iconos.dart, tipografia.dart) y úsalo desde ahí.
void main() {
  final archivos = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.path.replaceAll(r'\', '/'))
      .toList();

  List<String> buscar(RegExp patron, bool Function(String ruta) aplica) {
    final hallazgos = <String>[];
    for (final ruta in archivos.where(aplica)) {
      final lineas = File(ruta).readAsLinesSync();
      for (var i = 0; i < lineas.length; i++) {
        if (patron.hasMatch(lineas[i])) hallazgos.add('$ruta:${i + 1}  ${lineas[i].trim()}');
      }
    }
    return hallazgos;
  }

  bool fueraDeNucleo(String ruta) => !ruta.startsWith('lib/nucleo/');

  test('los colores solo se definen en nucleo/tema/colores.dart', () {
    expect(buscar(RegExp(r'Color\(0x|\bColors\.'), fueraDeNucleo), isEmpty);
  });

  test('los iconos solo se definen en nucleo/iconos.dart', () {
    expect(
      buscar(RegExp(r'\bIcons\.|CupertinoIcons\.|FontAwesomeIcons\.'), fueraDeNucleo),
      isEmpty,
    );
  });

  test('los tamaños y fuentes de texto solo se definen en nucleo/tema/tipografia.dart', () {
    expect(buscar(RegExp(r'fontSize:|fontFamily:'), fueraDeNucleo), isEmpty);
  });

  test('las vistas y widgets no usan HTTP directo (van por un repositorio)', () {
    expect(
      buscar(
        RegExp(r'''import\s+['"]package:http/'''),
        (ruta) => ruta.startsWith('lib/funcionalidades/') || ruta.startsWith('lib/compartido/'),
      ),
      isEmpty,
    );
  });
}
