import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import 'activity_log.dart';



class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController addressController =
  TextEditingController();

  final TextEditingController phoneController =
  TextEditingController();

  String status = '1';
  String role = '2';

  bool hidePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    addressController.dispose();
    phoneController.dispose();

    super.dispose();
  }

  void register() async {
    if (formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      try {
        DatabaseReference ref = FirebaseDatabase.instance.ref("registeration");
        final newEmail = emailController.text.trim().toLowerCase();

        // Same email fari register na thay
        final users = await ref.get();
        if (users.children.any((u) =>
        '${(u.value as Map)['email']}'.toLowerCase() == newEmail)) {
          throw 'This email is already registered';
        }
        DatabaseReference newUserRef = ref.push();

        await newUserRef.set({
          // 'id': newUserRef.key,
          'name': nameController.text.trim(),
          'email': newEmail,
          'password': passwordController.text.trim(),
          'address': addressController.text.trim(),
          'phone': int.parse(phoneController.text.trim()),
          'status': status,
          'role': role,
          'timestamp': DateTime.now().toIso8601String(),
        });

        // DD: FARMER_TABLE
        await FirebaseDatabase.instance
            .ref('farmer')
            .push()
            .set({'r_id': newUserRef.key, 'dp': ''});

        logActivity('New farmer registered', nameController.text.trim(), tab: 1);

        if (!mounted) return;


        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration Successful!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacementNamed(
          context,
          '/login',
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration Failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  InputDecoration inputDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text(
          'Registration',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                const SizedBox(height: 10),

                // ---------------- ICON ----------------

                Center(
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.green[100],
                    child: const Icon(
                      Icons.person_add,
                      size: 45,
                      color: Colors.green,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // ---------------- TITLE ----------------

                const Center(
                  child: Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                Center(
                  child: Text(
                    'Register your account',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 15,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ---------------- NAME ----------------

                TextFormField(
                  controller: nameController,
                  keyboardType: TextInputType.name,
                  maxLength: 50,
                  decoration: inputDecoration(
                    'Full Name',
                    Icons.person,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // ---------------- EMAIL ----------------

                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  maxLength: 50,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  ],
                  decoration: inputDecoration(
                    'Email Address',
                    Icons.email,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter email';
                    }

                    // Email must have @ and must end with .com
                    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.com$')
                        .hasMatch(value.trim())) {
                      return 'Enter a valid email with @ and .com';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // ---------------- PASSWORD ----------------

                TextFormField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  maxLength: 16,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: inputDecoration(
                    'Password',
                    Icons.lock,
                  ).copyWith(
                    helperText: '8-16 characters: A-Z, a-z, 0-9 ane @#\$ jeva chinh',
                    helperMaxLines: 2,
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          hidePassword = !hidePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }
                    if (value.contains(' ')) {
                      return 'Space is not allowed';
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
                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // ---------------- ADDRESS ----------------

                TextFormField(
                  controller: addressController,
                  keyboardType: TextInputType.streetAddress,
                  maxLength: 255,
                  maxLines: 3,
                  decoration: inputDecoration(
                    'Address',
                    Icons.location_on,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter address';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // ---------------- PHONE ----------------

                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  inputFormatters: [
                    // Only numbers, maximum 10, first digit 6 to 9
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      if (newValue.text.isEmpty ||
                          RegExp(r'^[6-9]').hasMatch(newValue.text)) {
                        return newValue;
                      }
                      return oldValue;
                    }),
                  ],
                  decoration: inputDecoration(
                    'Phone Number',
                    Icons.phone,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter phone number';
                    }

                    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(value)) {
                      return 'Enter a valid 10 digit mobile number';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // ---------------- STATUS ----------------
                //
                // DropdownButtonFormField<String>(
                //   value: status,
                //   decoration: inputDecoration(
                //     'Status',
                //     Icons.toggle_on,
                //   ),
                //   items: const [
                //     DropdownMenuItem(
                //       value: '1',
                //       child: Text('Active'),
                //     ),
                //     DropdownMenuItem(
                //       value: '0',
                //       child: Text('Inactive'),
                //     ),
                //   ],
                //   onChanged: (value) {
                //     setState(() {
                //       status = value!;
                //     });
                //   },
                // ),

                const SizedBox(height: 30),

                // ---------------- REGISTER BUTTON ----------------

                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Text(
                      'REGISTER',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ---------------- LOGIN ----------------

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account? ',
                    ),
                    TextButton(
                      onPressed: () {Navigator.pushReplacementNamed(
                        context,
                        '/login',
                      );},
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}