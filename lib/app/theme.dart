import 'package:flutter/material.dart';

ThemeData reclaimTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color pair(int light, int night) => Color(dark ? night : light);
  final primary = pair(0xff246d58, 0xff8ad5b5);
  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: pair(0xffffffff, 0xff103829),
        surface: pair(0xffffffff, 0xff19231f),
        surfaceContainer: pair(0xffe8efea, 0xff25332d),
        onSurface: pair(0xff172b24, 0xffe8f2ec),
        onSurfaceVariant: pair(0xff50665c, 0xffadc2b7),
        outlineVariant: pair(0xffd6e2d9, 0xff3a4d43),
        error: pair(0xffa63838, 0xffffb4ab),
      );
  final background = pair(0xfff6f8f5, 0xff101714);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: scheme.onSurface,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
  );
}
