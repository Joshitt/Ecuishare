import 'package:flutter/material.dart';

import 'colores.dart';

/// Tipografía de la app: Roboto, igual que la web. Los archivos están en
/// `assets/fuentes/` (declarados en `pubspec.yaml`), así se ve igual en
/// Android y en iOS.
///
/// En las pantallas usa `Theme.of(context).textTheme.titleLarge` y similares;
/// nunca un `fontSize` a mano.
abstract final class Tipografia {
  static const familia = 'Roboto';

  static const textos = TextTheme(
    // Logotipo de texto, como el de la web (`font-bold tracking-tight text-marino`)
    displaySmall: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -1, color: ColoresApp.primario),
    // Título grande de las pantallas principales
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: ColoresApp.texto),
    // Nombre del evento destacado
    headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: ColoresApp.texto),
    // Títulos de pantalla y de estados vacíos
    headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: ColoresApp.texto),
    // Título de la barra superior
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: ColoresApp.texto),
    // Títulos de tarjetas y secciones
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ColoresApp.texto),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ColoresApp.texto),
    // Texto normal
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: ColoresApp.texto),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: ColoresApp.texto),
    // Texto secundario (subtítulos, ayudas)
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: ColoresApp.textoSecundario),
    // Botones y etiquetas
    labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
  );
}
