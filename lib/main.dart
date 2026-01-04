import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project_mobile/booking_screen.dart';
import 'home_page.dart';
import 'majestic_hall_screen.dart';
import 'venues_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'admin_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Majestic Hall',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        primaryColor: const Color(0xFFEFB8C8),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Lora',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 2,
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/majestic': (context) => const MajesticHallScreen(),
        '/booking': (context) => const BookingScreen(),
        '/venues': (context) => const VenuesPage(),
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/admin': (context) => AdminLoginPage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
