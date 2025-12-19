// The original code for this file is correct and does not need modification.
import 'package:flutter/material.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'package:plant_new/services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled =
      NotificationService.instance.notificationsEnabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Notifications'),
          _buildSettingsCard(
            child: SwitchListTile(
              title: const Text('Enable Notifications',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              subtitle: const Text('Receive watering reminders'),
              value: _notificationsEnabled,
              onChanged: (bool value) async {
                await NotificationService.instance
                    .setNotificationsEnabled(value);
                if (value) {
                  await NotificationService.instance.requestPermissions();
                }
                if (!mounted) return;
                setState(() {
                  _notificationsEnabled = value;
                });
              },
              activeThumbColor: kPrimaryColor,
              secondary: const Icon(Icons.notifications_active_outlined,
                  color: kPrimaryColor),
            ),
          ),

          _buildSectionTitle('Account'),
          _buildSettingsCard(
            child: ListTile(
              title: const Text('Logout',
                  style: TextStyle(
                      fontWeight: FontWeight.w500, color: Colors.red)),
              leading: const Icon(Icons.logout, color: Colors.red),
              onTap: () {
                // Sign the user out
                FirebaseAuth.instance.signOut();

                // Navigate back to the root (which will be the AuthGate/Login)
                Navigator.pushNamedAndRemoveUntil(
                    context, '/', (route) => false);
              },
            ),
          ),
          _buildSettingsCard(
            child: ListTile(
              title: const Text('Edit Profile',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text(
                FirebaseAuth.instance.currentUser?.displayName ?? 'Set your name',
              ),
              leading: const Icon(Icons.person_outline, color: kPrimaryColor),
              onTap: _showEditProfileDialog,
            ),
          ),

          _buildSectionTitle('Legal'),
          _buildSettingsCard(
            child: ListTile(
              title: const Text('Privacy Policy',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              leading: const Icon(Icons.privacy_tip_outlined, color: kPrimaryColor),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _showPrivacyPolicy,
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Privacy Policy')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Privacy Policy',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Last Updated: ${DateTime.now().toString().split(' ')[0]}',
                  style: const TextStyle(color: kGreyColor),
                ),
                const SizedBox(height: 24),
                _buildPolicySection(
                  'Information We Collect',
                  '• Account information (email)\n'
                  '• Plant data (name, type, watering schedule)\n'
                  '• Images (user-selected photos)\n'
                  '• Device information (for authentication)',
                ),
                _buildPolicySection(
                  'How We Use Your Information',
                  '• To provide app functionality\n'
                  '• To authenticate users\n'
                  '• To store and sync data across devices\n'
                  '• To send watering reminders\n'
                  '• To display advertisements',
                ),
                _buildPolicySection(
                  'Third-Party Services',
                  '• Firebase (Google) - authentication and cloud storage\n'
                  '• Google Mobile Ads - advertising\n'
                  '• Google Play Services - required for Firebase on Android',
                ),
                _buildPolicySection(
                  'Permissions',
                  '• Internet access (required for cloud services)\n'
                  '• Photo library access (optional, for adding plant images)\n'
                  '• Notifications (optional, for watering reminders)',
                ),
                _buildPolicySection(
                  'Data Storage',
                  '• Local storage (on device)\n'
                  '• Cloud storage (Firebase, when user is logged in)',
                ),
                _buildPolicySection(
                  'User Rights',
                  '• Access to your data\n'
                  '• Deletion of your data\n'
                  '• Disable notifications\n'
                  '• Logout/delete account',
                ),
                _buildPolicySection(
                  'Advertising',
                  'This app uses Google Mobile Ads to display advertisements. '
                  'Google may collect and use data for personalized advertising. '
                  'You can learn more about Google\'s privacy practices at: '
                  'https://policies.google.com/privacy',
                ),
                _buildPolicySection(
                  'Contact Us',
                  'If you have any questions about this Privacy Policy, please contact us.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPolicySection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: kTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController(
          text: FirebaseAuth.instance.currentUser?.displayName,
        );
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Name',
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () {
                final displayName = controller.text;
                if (displayName.isNotEmpty) {
                  FirebaseAuth.instance.currentUser?.updateDisplayName(displayName);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8.0, 16.0, 8.0, 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: kGreyColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required Widget child}) {
    return Card(
      color: kCardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: child,
    );
  }
}