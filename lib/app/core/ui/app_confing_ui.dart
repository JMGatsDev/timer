import 'package:flutter/material.dart';

class AppConfingUi {
  AppConfingUi._();

  static const MaterialColor _primarySwatch = MaterialColor(0XFF0066B0, {
    50: Color(0XFF005c9e),
    100: Color(0XFF00528d),
    200: Color(0XFF00477b),
    300: Color(0XFF003d6a),
    400: Color(0XFF003358),
    500: Color(0XFF002946),
    600: Color(0XFF001f35),
    700: Color(0XFF001423),
    800: Color(0XFF000a12),
    900: Color(0XFF000000)
  });

  static const _inputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: Colors.grey),
  );

  static final _buttonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );

  static final ThemeData theme = ThemeData(
    useMaterial3: false,
    primarySwatch: _primarySwatch,
    primaryColor: const Color(0XFF0066B0),
    primaryColorLight: const Color(0XFF219FFF),
    brightness: Brightness.light,
    inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        enabledBorder: _inputBorder,
        focusedBorder: _inputBorder,
        labelStyle: TextStyle(color: Colors.black)),
    elevatedButtonTheme: _buttonTheme,
  );

  // azul mais claro para ter contraste no fundo escuro
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    primaryColor: const Color(0XFF4FA3E0),
    primaryColorLight: const Color(0XFF219FFF),
    colorScheme: const ColorScheme.dark(
      primary: Color(0XFF4FA3E0),
      secondary: Color(0XFF4FA3E0),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0XFF004A80)),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      enabledBorder: _inputBorder,
      focusedBorder: _inputBorder,
    ),
    elevatedButtonTheme: _buttonTheme,
  );

  /// Cinza de fundo de cards e barras, claro ou escuro conforme o tema.
  static Color softGrey(BuildContext context, {bool darker = false}) =>
      Theme.of(context).brightness == Brightness.dark
          ? (darker ? Colors.grey.shade700 : Colors.grey.shade800)
          : (darker ? Colors.grey.shade400 : Colors.grey.shade300);
}
