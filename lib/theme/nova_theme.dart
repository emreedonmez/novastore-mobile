// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const canvas = Color(0xFFF8F6F0);
const ink = Color(0xFF182822);
const leaf = Color(0xFFD9EDB7);
const muted = Color(0xFF536357);
const line = Color(0xFFE4E4DA);
const clay = Color(0xFF7C4A2F);

ThemeData novaTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: ink,
    primary: ink,
    onPrimary: Colors.white,
    surface: canvas,
    onSurface: ink,
    onSurfaceVariant: muted,
    secondaryContainer: leaf,
    onSecondaryContainer: ink,
    outline: const Color(0xFF687467),
    outlineVariant: line,
  );
  final base = ThemeData(colorScheme: colors, scaffoldBackgroundColor: canvas);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: const TextStyle(
        fontFamily: 'serif',
        fontSize: 35,
        height: 1.11,
        letterSpacing: -1.15,
        color: ink,
      ),
      headlineSmall: const TextStyle(
        fontFamily: 'serif',
        fontSize: 26,
        height: 1.15,
        letterSpacing: -.5,
        color: ink,
      ),
      titleLarge: const TextStyle(
        fontSize: 20,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      bodyMedium: const TextStyle(fontSize: 14, height: 1.4, color: muted),
    ),
    dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: canvas,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: ink, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      hintStyle: const TextStyle(color: muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
