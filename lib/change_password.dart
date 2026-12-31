
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool hideCurrent = true;
  bool hideNew = true;
  bool hideConfirm = true;
  bool isLoading = false;

  final Color green = const Color(0xff0B7A3B);

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email')?.trim().toLowerCase();

      debugPrint('Logged in email: $email');
      if (email == null || email.isEmpty) {
        throw Exception('Please login again.');
      }

      final ref =
      FirebaseDatabase.instance.ref('registeration');

      final snapshot = await ref.get();

      if (!snapshot.exists || snapshot.value == null) {
        throw Exception('User data not found.');
      }

      final users =
      Map<dynamic, dynamic>.from(snapshot.value as Map);

      String? userKey;
      String? storedPassword;

      users.forEach((key, value) {
        if (value is Map) {
          final userEmail =
          (value['email'] ?? '').toString().trim();

          if (userEmail.toLowerCase() == email.toLowerCase()) {
            userKey = key.toString();
            storedPassword =
                (value['password'] ?? '').toString();
          }
        }
      });

      if (userKey == null) {
        throw Exception('Account not found.');
      }

      if (storedPassword != currentController.text.trim()) {
        throw Exception('Current password is incorrect.');
      }

      await ref.child(userKey!).update({
        'password': newController.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      currentController.clear();
      newController.clear();
      confirmController.clear();

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback toggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xff173B28),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              Icons.lock_outline,
              color: green,
            ),
            suffixIcon: IconButton(
              onPressed: toggle,
              icon: Icon(
                obscure ? Icons.visibility_off : Icons.visibility,
                color: green,
              ),
            ),
            filled: true,
            fillColor: const Color(0xffF5FAF6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: green, width: 1.5),
            ),
          ),

          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'This field is required';
            }

            if (label == 'Current Password') {
              return null;
            }

            if (value.length > 16) {
              return 'Maximum 16 characters allowed';
            }

            if (value.length < 8) {
              return 'Minimum 8 characters required';
            }

            if (!RegExp(r'[A-Z]').hasMatch(value)) {
              return 'At least one capital letter required';
            }

            if (!RegExp(r'[a-z]').hasMatch(value)) {
              return 'At least one small letter required';
            }

            if (!RegExp(r'[0-9]').hasMatch(value)) {
              return 'At least one number required';
            }

            if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
              return 'At least one special character required';
            }

            if (label == 'New Password' &&
                value == currentController.text) {
              return 'New password must be different';
            }

            if (label == 'Confirm New Password' &&
                value != newController.text) {
              return 'Passwords do not match';
            }

            return null;
          },

        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5FAF6),
      appBar: AppBar(
        title: const Text(
          'Change Password',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xff075E2F),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  color: const Color(0xffDDF3E4),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  Icons.lock_reset,
                  size: 50,
                  color: green,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Create New Password',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff173B28),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Enter your current password and create a new secure password.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    passwordField(
                      label: 'Current Password',
                      hint: 'Enter current password',
                      controller: currentController,
                      obscure: hideCurrent,
                      toggle: () {
                        setState(() => hideCurrent = !hideCurrent);
                      },
                    ),

                    const SizedBox(height: 20),

                    passwordField(
                      label: 'New Password',
                      hint: 'Enter new password',
                      controller: newController,
                      obscure: hideNew,
                      toggle: () {
                        setState(() => hideNew = !hideNew);
                      },
                    ),

                    const SizedBox(height: 20),

                    passwordField(
                      label: 'Confirm New Password',
                      hint: 'Confirm new password',
                      controller: confirmController,
                      obscure: hideConfirm,
                      toggle: () {
                        setState(() => hideConfirm = !hideConfirm);
                      },
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed:
                        isLoading ? null : changePassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : const Text(
                          'UPDATE PASSWORD',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
