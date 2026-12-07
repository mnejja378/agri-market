import 'screens/catalog_screen.dart';

import 'package:material_ui/material_ui.dart';

const forestGreen = Color(0xFF064E3B);
const primaryGreen = Color(0xFF15803D);
const accentGreen = Color(0xFF84CC16);
const marketBackground = Color(0xFFF8FAF5);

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
          onSurface: const Color(0xFF162B22),
        ),
        scaffoldBackgroundColor: marketBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: marketBackground,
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
          headlineSmall: TextStyle(fontWeight: FontWeight.w800),
          titleLarge: TextStyle(fontWeight: FontWeight.w800),
          titleMedium: TextStyle(fontWeight: FontWeight.w700),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: marketBackground,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDDE6DA)),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
        ),
      ),
      home: const CatalogScreen(),
    );
  }
}
