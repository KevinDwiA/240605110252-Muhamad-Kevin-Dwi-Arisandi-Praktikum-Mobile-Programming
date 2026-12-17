import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await ThemeService.load();

  runApp(const RasaApp());
}

class RasaApp extends StatelessWidget {
  const RasaApp({super.key});

  ThemeData buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB74423),
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFFFFA786) : const Color(0xFFB74423),
      onPrimary: isDark ? const Color(0xFF432013) : Colors.white,
      surface: isDark ? const Color(0xFF202923) : const Color(0xFFFFFAF3),
      onSurface: isDark ? const Color(0xFFE9EFEA) : const Color(0xFF243C30),
      onSurfaceVariant:
          isDark ? const Color(0xFFB7C3BB) : const Color(0xFF615B55),
    );

    final background =
        isDark ? const Color(0xFF151C18) : const Color(0xFFFFFAF3);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF26322B) : const Color(0xFFFDEEE8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF28332C) : Colors.white,
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:
            isDark ? const Color(0xFF202923) : const Color(0xFFFFFAF3),
        indicatorColor:
            isDark ? const Color(0xFF604235) : const Color(0xFFFFD9D0),
        elevation: 2,
        height: 70,
      ),
      dividerColor: scheme.outlineVariant,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.mode,
      builder: (context, currentMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Rasa',
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: currentMode,
          themeAnimationDuration: const Duration(milliseconds: 250),
          home: const AuthGate(),
        );
      },
    );
  }
}
