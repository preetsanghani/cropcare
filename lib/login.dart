import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'forgot_password.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool rememberMe = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      String emailInput = emailController.text.trim();
      String passwordInput = passwordController.text.trim();

      try {
        DatabaseReference ref = FirebaseDatabase.instance.ref("registeration");
        DataSnapshot snapshot = await ref.get();

        if (!mounted) return;

        if (snapshot.exists && snapshot.value != null) {
          Map<dynamic, dynamic> users = Map<dynamic, dynamic>.from(snapshot.value as Map);

          Map<dynamic, dynamic>? matchedUser;

          users.forEach((key, value) {
            if (value is Map) {
              String email = (value['email'] ?? '').toString().trim();
              String password = (value['password'] ?? '').toString().trim();

              if (email.toLowerCase() == emailInput.toLowerCase() && password == passwordInput) {
                matchedUser = value;
              }
            }
          });

          if (matchedUser != null) {
            // status '0' = inactive, etle login atkavo
            if (matchedUser!['status'].toString() == '0') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Your account is inactive')),
              );
              return;
            }
            String role = (matchedUser!['role'] ?? '1').toString();
            String name = (matchedUser!['name'] ?? 'aedmin').toString();
            final prefs = await SharedPreferences.getInstance();

            await prefs.setBool('isLoggedIn', true);
            await prefs.setString('role', role);
            await prefs.setString('name', name);
            await prefs.setString('email', emailInput.toLowerCase().trim());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Welcome, $name!"),
                backgroundColor: const Color(0xff075E2F),
              ),
            );

            // Navigate according to role ('1' = Admin -> '/admin', '2' = Farmer -> '/farmers')
            if (role == '1') {
              Navigator.pushReplacementNamed(context, '/admin');
            } else {
              Navigator.pushReplacementNamed(context, '/farmers');
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Invalid email or password"),
                backgroundColor: Colors.red,
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("No registered users found. Please register first."),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Login error: $e"),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5FAF6),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // =========================
              // TOP GREEN SECTION
              // =========================
              Container(
                width: double.infinity,
                height: 230,

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff075E2F),
                      Color(0xff0B7A3B),
                      Color(0xff19A84A),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),

                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(45),
                    bottomRight: Radius.circular(45),
                  ),
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    // LOGO
                    Container(
                      height: 110,
                      width: 110,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white, // halko kaach jevo shade
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/transparent logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "CropCare",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Smart Farm Monitoring System",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // =========================
              // LOGIN CARD
              // =========================
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 25,
                ),

                child: Container(
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text(
                          "Welcome Back 👋",
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff173B28),
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          "Login to manage your farm",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // EMAIL
                        const Text(
                          "Email Address",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xff173B28),
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextFormField(
                          controller: emailController,

                          keyboardType: TextInputType.emailAddress,

                          decoration: InputDecoration(
                            hintText: "Enter your email",

                            prefixIcon: const Icon(
                              Icons.email_outlined,
                              color: Color(0xff0B7A3B),
                            ),

                            filled: true,
                            fillColor: const Color(0xffF5FAF6),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xff19A84A),
                                width: 1.5,
                              ),
                            ),
                          ),

                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter email";
                            }

                            if (!value.contains("@")) {
                              return "Enter a valid email";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // PASSWORD
                        const Text(
                          "Password",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xff173B28),
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextFormField(
                          controller: passwordController,

                          obscureText: obscurePassword,

                          decoration: InputDecoration(
                            hintText: "Enter your password",

                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: Color(0xff0B7A3B),
                            ),

                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword =
                                  !obscurePassword;
                                });
                              },

                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,

                                color: const Color(0xff0B7A3B),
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
                              borderSide: const BorderSide(
                                color: Color(0xff19A84A),
                                width: 1.5,
                              ),
                            ),
                          ),

                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter password";
                            }

                            if (value.length < 6) {
                              return "Password must be 6 characters";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 10),

                        // REMEMBER + FORGOT
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: rememberMe,
                                    onChanged: (value) {
                                      setState(() {
                                        rememberMe = value ?? false;
                                      });
                                    },
                                    activeColor: Colors.green.shade700,
                                  ),
                                  const Flexible(
                                    child: Text(
                                      "Remember me",
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ForgotPasswordPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                "Forgot Password?",
                                style: TextStyle(
                                  color: Color(0xFF087A43),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        // LOGIN BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 52,

                          child: ElevatedButton(
                            onPressed: isLoading ? null : login,

                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                              const Color(0xff0B7A3B),

                              foregroundColor: Colors.white,

                              elevation: 4,

                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(15),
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
                                    "LOGIN",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // REGISTER
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,

                          children: [

                            const Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),

                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  '/registration',
                                );
                              },

                              child: const Text(
                                "Register",
                                style: TextStyle(
                                  color: Color(0xff075E2F),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "🌱 Grow Smart • Farm Better • CropCare",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}