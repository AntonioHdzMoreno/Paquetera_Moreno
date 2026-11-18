import 'package:flutter/material.dart';

class TemaConfig {
  static const Color colorPrimario = Color(0xFFC62828);
  static const Color colorBlanco = Color(0xFFFFFFFF);
  static const Color colorFondoSuave = Color(0xFFF5F5F5);
  static const Color colorTextoPrincipal = Color(0xFF111111);
  static const Color colorTextoSecundario = Color(0xFF4F4F4F);
  static const Color colorBorde = Color(0xFFD9D9D9);

  // Funcionalidad de la función: Construye y devuelve el tema visual oficial de Paquetería Moreno.
  static ThemeData obtenerTemaClaro() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: colorBlanco,
      colorScheme: const ColorScheme.light(
        primary: colorPrimario,
        onPrimary: colorBlanco,
        surface: colorBlanco,
        onSurface: colorTextoPrincipal,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: colorPrimario,
        foregroundColor: colorBlanco,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorBlanco,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorFondoSuave,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: colorBorde),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorPrimario,
          foregroundColor: colorBlanco,
          minimumSize: const Size(double.infinity, 52),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorTextoPrincipal,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: colorTextoPrincipal, width: 1.5),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorFondoSuave,
        labelStyle: const TextStyle(color: colorTextoPrincipal),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: colorBorde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: colorBorde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: colorPrimario, width: 2),
        ),
      ),
    );
  }
}
