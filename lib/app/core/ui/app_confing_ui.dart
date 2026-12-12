import 'package:flutter/material.dart';

/// Tema do app (Material 3) gerado a partir do azul do Job Timer.
class AppConfingUi {
  AppConfingUi._();

  static const seed = Color(0XFF0167B2);

  static ThemeData _build(Brightness brightness) {
    final scheme =
        // fidelity mantém o azul da marca vivo (o padrão deixa o tom apagado)
        ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final radius = BorderRadius.circular(14);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      primaryColor: scheme.primary,
      // fatia "usado" do gráfico
      primaryColorLight: brightness == Brightness.light
          ? const Color(0XFF219FFF)
          : const Color(0XFF63B8FF),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
            borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    );
  }

  static final ThemeData theme = _build(Brightness.light);
  static final ThemeData darkTheme = _build(Brightness.dark);

  /// Fundo de cards e barras, conforme o tema.
  static Color softGrey(BuildContext context, {bool darker = false}) {
    final scheme = Theme.of(context).colorScheme;
    return darker ? scheme.outlineVariant : scheme.surfaceContainerHighest;
  }
}
