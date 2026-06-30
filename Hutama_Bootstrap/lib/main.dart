import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/restaurant_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SakuraKitchenApp());
}

class SakuraKitchenApp extends StatelessWidget {
  const SakuraKitchenApp({super.key});

  static const _gold = Color(0xFFD4AF37);
  static const _goldDark = Color(0xFFB8960C);
  static const _cream = Color(0xFFFFF8F0);
  static const _charcoal = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sakura Kitchen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _gold,
          primary: _gold,
          onPrimary: _charcoal,
          surface: _cream,
          onSurface: _charcoal,
        ),
        scaffoldBackgroundColor: _cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: _charcoal,
          foregroundColor: _gold,
          elevation: 0,
        ),
        iconTheme: const IconThemeData(color: _gold),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: _charcoal,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: _gold.withValues(alpha: 0.15),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: _gold);
            }
            return IconThemeData(color: Colors.grey[600]);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: _goldDark, fontWeight: FontWeight.w600);
            }
            return TextStyle(color: Colors.grey[600]);
          }),
        ),
        fontFamily: 'Roboto',
      ),
      home: const RestaurantScreen(),
    );
  }
}
