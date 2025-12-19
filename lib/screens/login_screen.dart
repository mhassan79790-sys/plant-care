import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_new/models/plant_model.dart';
import 'package:plant_new/services/database_service.dart';
import 'package:plant_new/services/notification_service.dart';

// 1. Convert to StatefulWidget
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 2. Add Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 3. Create Sign In Function
  Future<void> _signIn() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      // Sign in with Firebase Auth
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await _handleUserDataForCurrentAccount();

      // Navigate on success
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/main');
      }

    } on FirebaseAuthException catch (e) {
      // Handle errors
      String message = 'An error occurred. Please check your credentials.';
      if (e.code == 'user-not-found') {
        message = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        message = 'Wrong password provided.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An unknown error occurred.'), backgroundColor: Colors.red),
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _handleUserDataForCurrentAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (email == null) return;

    final prefs = Hive.box('app_prefs');
    final String? lastEmail = prefs.get('lastUserEmail') as String?;
    if (lastEmail == email) return;

    final plantsBox = Hive.box<Plant>(PlantRepository.boxName);
    await plantsBox.clear();

    await NotificationService.instance.cancelAll();

    await prefs.put('lastUserEmail', email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'Login',
                style: TextStyle(
                  color: kTextColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "It's time to return to the soil! Log in to your account and keep growing. 🌱",
                style: TextStyle(
                  color: kGreyColor,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 48),

              // Email Field
              _buildTextField(context, 'Email', Icons.email_outlined, controller: _emailController),
              const SizedBox(height: 16),

              // Password Field
              _buildTextField(context, 'Password', Icons.lock_outline, isPassword: true, controller: _passwordController),
              const SizedBox(height: 16),

              // Forgot Password
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Login Button
              ElevatedButton(
                onPressed: _isLoading ? null : _signIn, // 4. Call _signIn
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                // 5. Show loading indicator
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Login', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 32),

              // "Or" Divider
              Row(
                children: [
                  Expanded(child: Divider(color: kGreyColor.withValues(alpha: 0.5))),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text('Or', style: TextStyle(color: kGreyColor)),
                  ),
                  Expanded(child: Divider(color: kGreyColor.withValues(alpha: 0.5))),
                ],
              ),
              const SizedBox(height: 32),

              // Social Logins
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSocialButton('assets/icons/google.svg', () {}),
                  const SizedBox(width: 24),
                  _buildSocialButton('assets/icons/apple.svg', () {}),
                ],
              ),
              const SizedBox(height: 48),

              // Sign Up
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? ", style: TextStyle(color: kTextColor)),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/signup');
                    },
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 6. Update _buildTextField
  Widget _buildTextField(BuildContext context, String label, IconData icon, {bool isPassword = false, required TextEditingController controller}) {
    return TextField(
      controller: controller, // Use the controller
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kGreyColor),
        prefixIcon: Icon(icon, color: kGreyColor),
        filled: true,
        fillColor: kCardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kPrimaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildSocialButton(String assetPath, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(16),
        side: BorderSide(color: kGreyColor.withValues(alpha: 0.5)),
      ),
      child: SvgPicture.asset(
        assetPath,
        height: 24,
        width: 24,
      ),
    );
  }
}