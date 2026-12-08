import 'package:flutter/material.dart';

import 'colores.dart';
import 'dimensiones.dart';
import 'tipografia.dart';

/// Arma el `ThemeData` con los colores, la tipografía y las dimensiones.
///
/// Aquí se decide cómo se ven los componentes de Material (botones, campos,
/// tarjetas, barras). Las pantallas no les ponen estilo a mano: lo heredan.
abstract final class TemaApp {
  static ThemeData get claro {
    const esquema = ColorScheme(
      brightness: Brightness.light,
      primary: ColoresApp.primario,
      onPrimary: ColoresApp.sobreColor,
      secondary: ColoresApp.secundario,
      onSecondary: ColoresApp.sobreColor,
      tertiary: ColoresApp.acento,
      onTertiary: ColoresApp.sobreColor,
      error: ColoresApp.error,
      onError: ColoresApp.sobreColor,
      surface: ColoresApp.superficie,
      onSurface: ColoresApp.texto,
      onSurfaceVariant: ColoresApp.textoSecundario,
      surfaceContainerHighest: ColoresApp.fondoSuave,
      outline: ColoresApp.borde,
      outlineVariant: ColoresApp.borde,
    );

    final bordeRedondeado = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimensiones.radioM),
    );

    OutlineInputBorder bordeCampo(Color color, [double grosor = Dimensiones.grosorBorde]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensiones.radioM),
          borderSide: BorderSide(color: color, width: grosor),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: Tipografia.familia,
      textTheme: Tipografia.textos,
      scaffoldBackgroundColor: ColoresApp.fondo,

      // Barra superior: franja de color, título centrado y sin elevación.
      appBarTheme: AppBarTheme(
        backgroundColor: ColoresApp.primario,
        foregroundColor: ColoresApp.sobreColor,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: Tipografia.textos.titleLarge?.copyWith(color: ColoresApp.sobreColor),
        iconTheme: const IconThemeData(color: ColoresApp.sobreColor, size: Dimensiones.iconoL),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ColoresApp.primario,
          foregroundColor: ColoresApp.sobreColor,
          minimumSize: const Size.fromHeight(Dimensiones.alturaBoton),
          shape: bordeRedondeado,
          textStyle: Tipografia.textos.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ColoresApp.primario,
          minimumSize: const Size.fromHeight(Dimensiones.alturaBoton),
          side: const BorderSide(color: ColoresApp.primario),
          shape: bordeRedondeado,
          textStyle: Tipografia.textos.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ColoresApp.secundario,
          textStyle: Tipografia.textos.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColoresApp.superficie,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Dimensiones.espacioM,
          vertical: Dimensiones.espacioM,
        ),
        border: bordeCampo(ColoresApp.borde),
        enabledBorder: bordeCampo(ColoresApp.borde),
        focusedBorder: bordeCampo(ColoresApp.secundario, 2),
        errorBorder: bordeCampo(ColoresApp.error),
        focusedErrorBorder: bordeCampo(ColoresApp.error, 2),
        labelStyle: Tipografia.textos.bodyMedium?.copyWith(color: ColoresApp.textoSecundario),
        hintStyle: Tipografia.textos.bodyMedium?.copyWith(color: ColoresApp.textoSecundario),
      ),

      cardTheme: CardThemeData(
        color: ColoresApp.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensiones.radioM),
          side: const BorderSide(color: ColoresApp.borde),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ColoresApp.acento,
        foregroundColor: ColoresApp.sobreColor,
        shape: bordeRedondeado,
      ),

      // Chips de filtro (Movil.txt, "Catálogo de recursos"): píldoras; la activa, rellena.
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected) ? ColoresApp.primario : ColoresApp.superficie,
        ),
        labelStyle: Tipografia.textos.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (estados) => estados.contains(WidgetState.selected) ? ColoresApp.sobreColor : ColoresApp.texto,
          ),
        ),
        side: const BorderSide(color: ColoresApp.borde),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),

      // Barra inferior (Movil.txt).
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ColoresApp.superficie,
        indicatorColor: ColoresApp.secundario.withValues(alpha: 0.12),
        elevation: 1,
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            size: Dimensiones.iconoM,
            color: estados.contains(WidgetState.selected)
                ? ColoresApp.primario
                : ColoresApp.textoSecundario,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => Tipografia.textos.labelMedium?.copyWith(
            color: estados.contains(WidgetState.selected)
                ? ColoresApp.primario
                : ColoresApp.textoSecundario,
            fontWeight: estados.contains(WidgetState.selected) ? FontWeight.bold : null,
          ),
        ),
      ),

      // Pestañas dentro de una pantalla (Movil.txt, "Mis eventos").
      tabBarTheme: TabBarThemeData(
        labelColor: ColoresApp.secundario,
        unselectedLabelColor: ColoresApp.textoSecundario,
        labelStyle: Tipografia.textos.titleSmall,
        unselectedLabelStyle: Tipografia.textos.bodyMedium,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: ColoresApp.secundario, width: 3),
          borderRadius: BorderRadius.all(Radius.circular(3)),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: ColoresApp.borde,
      ),

      dividerTheme: const DividerThemeData(color: ColoresApp.borde, thickness: 1, space: 1),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ColoresApp.texto,
        contentTextStyle: Tipografia.textos.bodyMedium?.copyWith(color: ColoresApp.sobreColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensiones.radioS)),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ColoresApp.secundario),
    );
  }
}
