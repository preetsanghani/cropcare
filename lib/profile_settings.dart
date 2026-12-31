
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() =>
      _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  DatabaseReference? userRef; // login vala user no record

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';
    final users = await FirebaseDatabase.instance.ref('registeration').get();

    for (final user in users.children) {
      final data = user.value as Map;
      if ('${data['email']}'.toLowerCase() == email) {
        userRef = user.ref;
        nameController.text = '${data['name']}';
        emailController.text = '${data['email']}';
        phoneController.text = '${data['phone'] ?? ''}';
      }
    }
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate() || userRef == null) return;

    // Email login mate che, etle badalta nathi
    await userRef!.update({
      'name': nameController.text.trim(),
      'phone': int.parse(phoneController.text.trim()),
    });
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLength: label == 'Full Name' ? 50 : null,
          readOnly: readOnly,
          keyboardType: keyboardType,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          // Phone: khali aankda, 10 sudhi, sharuaat 6 thi 9
          inputFormatters: label == 'Phone Number'
              ? [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
            TextInputFormatter.withFunction((oldValue, newValue) =>
            newValue.text.isEmpty ||
                RegExp(r'^[6-9]').hasMatch(newValue.text)
                ? newValue
                : oldValue),
          ]
              : null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.green.shade700),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.green,
                width: 1.5,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter $label';
            }
            if (label == 'Email' && !value.contains('@')) {
              return 'Enter a valid email';
            }
            if (label == 'Phone Number' &&
                !RegExp(r'^[6-9][0-9]{9}$').hasMatch(value.trim())) {
              return 'Enter a valid 10 digit mobile number';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        title: const Text(
          'Profile Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: Colors.green.shade100,
                child: Icon(
                  Icons.person,
                  size: 65,
                  color: Colors.green.shade800,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Admin Profile',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              buildField(
                label: 'Full Name',
                icon: Icons.person_outline,
                controller: nameController,
              ),

              const SizedBox(height: 18),

              buildField(
                label: 'Email',
                icon: Icons.email_outlined,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                readOnly: true,
              ),

              const SizedBox(height: 18),

              buildField(
                label: 'Phone Number',
                icon: Icons.phone_outlined,
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
