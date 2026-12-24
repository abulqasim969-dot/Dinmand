import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
      title: 'ہنرمند پاکستان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandTeal,
          primary: brandTeal,
          surface: brandWhite,
        ),
        scaffoldBackgroundColor: brandWhite,
        appBarTheme: const AppBarTheme(
          backgroundColor: brandTeal,
          foregroundColor: brandWhite,
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: brandTeal,
            foregroundColor: brandWhite,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F8F8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: brandTeal, width: 1.5),
          ),
        ),
        cardTheme: CardTheme(
          color: brandWhite,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE7EEEE)),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
      routes: {
        '/admin-login': (_) => const Directionality(
              textDirection: TextDirection.rtl,
              child: AdminLoginScreen(),
            ),
        '/admin': (_) => const Directionality(
              textDirection: TextDirection.rtl,
              child: AdminScreen(),
            ),
      },
    );
  }
}
