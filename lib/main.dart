import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/home_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/admin_screen.dart';

const Color brandTeal = Color(0xFF176B68);
const Color brandWhite = Color(0xFFFFFFFF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const HunarmandPakistanApp());
}

class HunarmandPakistanApp extends StatelessWidget {
  const HunarmandPakistanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ہنرمند پاکستان',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandTeal,
          surface: brandWhite,
        ),
        scaffoldBackgroundColor: brandWhite,
        appBarTheme: const AppBarTheme(
          backgroundColor: brandTeal,
          foregroundColor: brandWhite,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: brandTeal,
            foregroundColor: brandWhite,
          ),
        ),
        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(
          backgroundColor: brandTeal,
          foregroundColor: brandWhite,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: const HomeScreen(),
      routes: {
        '/admin-login': (context) => const AdminLoginScreen(),
        '/admin': (context) => const AdminScreen(),
      },
    );
  }
}
