
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState
    extends State<ForgotPasswordPage> {

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController =
  TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  // Stops wrong phone numbers while typing:
  // first digit must be 6-9 and maximum 10 digits
  final phoneLimit = TextInputFormatter.withFunction((oldValue, newValue) {
    final text = newValue.text;
    final onlyDigits = RegExp(r'^[0-9]+$').hasMatch(text);

    if (onlyDigits && !RegExp(r'^[6-9][0-9]{0,9}$').hasMatch(text)) {
      return oldValue;
    }
    return newValue;
  });

  // Email OR 10 digit mobile number
  String? validateEmailOrPhone(String? value) {
    final input = value?.trim() ?? '';

    if (input.isEmpty) {
      return 'Please enter Email or Phone Number';
    }

    if (RegExp(r'^[0-9]+$').hasMatch(input)) {
      if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(input)) {
        return 'Enter a valid 10 digit mobile number';
      }
      return null;
    }

    // Email must have @ and must end with .com
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.com$').hasMatch(input)) {
      return 'Enter a valid email with @ and .com';
    }
    return null;
  }

  void sendOTP() {
    if (!formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("OTP functionality will be added here"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFEF8),

      body: SafeArea(
        child: Stack(
          children: [

            // Top Left Decoration
            Positioned(
              top: -30,
              left: -30,
              child: Icon(
                Icons.eco,
                size: 90,
                color: Colors.green.shade400,
              ),
            ),

            // Bottom Right Decoration
            Positioned(
              bottom: -20,
              right: -20,
              child: Icon(
                Icons.eco,
                size: 100,
                color: Colors.green.shade400,
              ),
            ),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    const SizedBox(height: 20),

                    // Logo
                    Center(
                      child: Column(
                        children: [

                          Icon(
                            Icons.eco,
                            size: 55,
                            color: Colors.green.shade700,
                          ),

                          const Text(
                            "CropCare",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 65),

                    // Heading
                    const Text(
                      "Forgot Password?",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF064E3B),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Enter your registered email/phone",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Email Field
                    Form(
                      key: formKey,
                      child: TextFormField(
                        controller: emailController,
                        validator: validateEmailOrPhone,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                          phoneLimit,
                        ],
                        autovalidateMode:
                        AutovalidateMode.onUserInteraction,
                        keyboardType: TextInputType.emailAddress,

                        decoration: InputDecoration(
                          hintText: "Email / Phone Number",
                          hintStyle:
                          const TextStyle(fontSize: 12),

                          prefixIcon: const Icon(
                            Icons.person_outline,
                            size: 20,
                            color: Color(0xFF064E3B),
                          ),

                          filled: true,
                          fillColor: Colors.white,

                          contentPadding:
                          const EdgeInsets.symmetric(
                            vertical: 15,
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.green.shade100,
                            ),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.green.shade100,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Send OTP Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: ElevatedButton(
                        onPressed: sendOTP,

                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          const Color(0xFF006B3C),

                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(25),
                          ),
                        ),

                        child: const Text(
                          "Send OTP",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Back To Login
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        icon: const Icon(
                          Icons.arrow_back,
                          size: 15,
                          color: Color(0xFF064E3B),
                        ),

                        label: const Text(
                          "Back to Login",
                          style: TextStyle(
                            color: Color(0xFF064E3B),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
