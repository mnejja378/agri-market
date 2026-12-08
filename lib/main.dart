import 'screens/catalog_screen.dart';

import 'package:material_ui/material_ui.dart';

const forestGreen = Color(0xFF073B25);
const primaryGreen = Color(0xFF078A0C);
const accentGreen = Color(0xFFB3E956);
const marketBackground = Color(0xFFFEFFFD);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp applique le thème et ouvre le catalogue au démarrage.
    return MaterialApp(
      title: 'AgriMarket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primaryGreen).copyWith(
          primary: primaryGreen,
          secondary: forestGreen,
          tertiary: accentGreen,
          surface: Colors.white,
          onSurface: const Color(0xFF101610),
          error: const Color(0xFFC8101F),
        ),
        scaffoldBackgroundColor: marketBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          foregroundColor: forestGreen,
          titleTextStyle: TextStyle(
            color: forestGreen,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
          headlineSmall: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
          titleLarge: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
          titleMedium: TextStyle(fontWeight: FontWeight.w700),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          filled: true,
          fillColor: const Color(0xFFF2F4F1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFD9DDD7)),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 1,
          shadowColor: const Color(0x33102D21),
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE8EBE7)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(90, 36),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(90, 36),
            foregroundColor: forestGreen,
            side: const BorderSide(color: Color(0xFF639873)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          shape: CircleBorder(),
        ),
      ),
      home: const CatalogScreen(),
    );
  }
}
