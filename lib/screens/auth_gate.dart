import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:plant_new/screens/login_screen.dart';
import 'package:plant_new/screens/main_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Listen to the authentication state changes
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // If snapshot has no data (still checking)
        if (!snapshot.hasData) {
          // You could show a loading spinner here
          return const LoginScreen();
        }

        // If user is logged in, show MainScreen
        if (snapshot.data != null) {
          return const MainScreen();
        }

        // If user is not logged in, show LoginScreen
        return const LoginScreen();
      },
    );
  }
}