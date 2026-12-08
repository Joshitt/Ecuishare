import 'package:flutter/painting.dart';

/// ★ ÚNICO lugar de colores de la app.
///
/// Los nombres dicen para qué se usa el color (primario, error...), no qué
/// tono es, para que el nombre siga siendo cierto si cambias el valor.
/// Paleta tomada de la web (`tailwind.config.js`).
///
/// Regla: ningún archivo fuera de `lib/nucleo/` escribe un color a mano.
/// La prueba `test/reglas/estilos_centralizados_test.dart` lo vigila.
abstract final class ColoresApp {
  // Marca
  //static const primario = Color.fromARGB(255, 240, 16, 65); 
  static const primario = Color(0xFF132B4B); // marino
  static const secundario = Color(0xFF2464AC); // azul medio
  static const acento = Color(0xFF1DA39E); // turquesa

  // Estados
  static const exito = Color(0xFF2E7D52);
  static const advertencia = Color(0xFFEDBA4D);
  static const error = Color(0xFFB23A34);
  static const neutro = textoSecundario; // algo ya cerrado
  static const prioridad = secundario; // se puede pedir quitándoselo a un nivel inferior

  // Superficies
  static const fondo = Color(0xFFF7F9FB);
  static const fondoSuave = Color(0xFFEDF1F4);
  static const superficie = Color(0xFFFFFFFF);
  static const borde = Color(0xFFD5DCE3);

  // Texto
  static const texto = Color(0xFF1C1C1C);
  static const textoSecundario = Color(0xFF5A6573);

  /// Texto e iconos sobre un fondo de color (primario, error...).
  static const sobreColor = Color(0xFFFFFFFF);
}
