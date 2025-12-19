import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:plant_new/firebase_options.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:plant_new/screens/auth_gate.dart';
import 'package:plant_new/screens/signup_screen.dart';
import 'package:plant_new/screens/main_screen.dart';
import 'package:plant_new/screens/login_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_new/models/plant_model.dart';
import 'package:plant_new/services/database_service.dart';
import 'package:plant_new/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await MobileAds.instance.initialize();
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(PlantAdapter().typeId)) {
    Hive.registerAdapter(PlantAdapter());
  }
  await Hive.openBox<Plant>(PlantRepository.boxName);
  await Hive.openBox('app_prefs');
  await NotificationService.instance.initialize();
  await NotificationService.instance.requestPermissions();
  runApp(const PlantApp());
}

class PlantApp extends StatelessWidget {
  const PlantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        scaffoldBackgroundColor: kBeige,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      // We will create AuthGate to decide which page to show first
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthGate(), // Changed from LoginScreen
        '/signup': (context) => const SignupScreen(),
        '/main': (context) => const MainScreen(),
        // You might want a specific route for login just in case
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}