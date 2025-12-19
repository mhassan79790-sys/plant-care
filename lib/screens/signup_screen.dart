import 'package:flutter/material.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_new/models/plant_model.dart';
import 'package:plant_new/services/database_service.dart';
import 'package:plant_new/services/notification_service.dart';

// 1. Convert to StatefulWidget
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // 2. Add Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); // For your name field
  bool _isLoading = false; // To show loading indicator

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // 3. Create Sign Up Function
  Future<void> _signUp() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      // Create user with Firebase Auth
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Update the display name using the full name field
      final user = credential.user;
      final fullName = _nameController.text.trim();
      if (user != null && fullName.isNotEmpty) {
        await user.updateDisplayName(fullName);
      }

      await _handleUserDataForCurrentAccount();

      // On success, navigate to the main app screen
      // The AuthGate will automatically handle this, but explicit navigation is fine
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/main');
      }

    } on FirebaseAuthException catch (e) {
      // Handle errors
      String message = 'An error occurred. Please try again.';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists for that email.';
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
                'Create Account',
                style: TextStyle(
                  color: kTextColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Let's get you started. Create an account to save your plant progress.",
                style: TextStyle(
                  color: kGreyColor,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 48),

              // Full Name Field
              _buildTextField(context, 'Full Name', Icons.person_outline, controller: _nameController),
              const SizedBox(height: 16),

              // Email Field
              _buildTextField(context, 'Email', Icons.email_outlined, controller: _emailController),
              const SizedBox(height: 16),

              // Password Field
              _buildTextField(context, 'Password', Icons.lock_outline, isPassword: true, controller: _passwordController),
              const SizedBox(height: 32),

              // Sign Up Button
              ElevatedButton(
                onPressed: _isLoading ? null : _signUp, // 4. Call _signUp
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
                    : const Text('Create Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 32),

              // Already have an account
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? ", style: TextStyle(color: kTextColor)),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Go back to Login screen
                    },
                    child: const Text(
                      'Sign In',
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

  // 6. Update _buildTextField to accept a controller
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
}