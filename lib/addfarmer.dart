import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import 'activity_log.dart';

class AddFarmerPage extends StatefulWidget {
  const AddFarmerPage({super.key});

  @override
  State<AddFarmerPage> createState() => _AddFarmerPageState();
}

class _AddFarmerPageState extends State<AddFarmerPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final address = TextEditingController();

  String status = '1';
  bool isLoading = false;
  bool hidePassword = true;

  static const green = Color(0xff087D50);
  static const darkGreen = Color(0xff064E3B);

  @override
  void dispose() {
    for (final c in [name, email, phone, password, address]) {
      c.dispose();
    }
    super.dispose();
  }

  void showMessage(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: color),
    );
  }

  Future<void> saveFarmer() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      final ref = FirebaseDatabase.instance.ref('registeration');
      final newEmail = email.text.trim().toLowerCase();

      // Same email should not be added twice
      final data = (await ref.get()).value;
      final exists = data is Map &&
          data.values.any((u) =>
          u is Map && u['email'].toString().toLowerCase() == newEmail);

      if (!mounted) return;
      if (exists) {
        showMessage('This email is already registered', Colors.red);
        return;
      }

      final user = ref.push();
      await user.set({
        'name': name.text.trim(),
        'email': newEmail,
        'phone': int.parse(phone.text),
        'password': password.text.trim(),
        'address': address.text.trim(),
        'status': status,
        'role': '2', // 2 = farmer
        'timestamp': DateTime.now().toIso8601String(),
      });
      // DD: FARMER_TABLE
      await FirebaseDatabase.instance.ref('farmer').push().set({'r_id': user.key, 'dp': ''});

      if (!mounted) return;
      logActivity('New farmer added', name.text.trim(), tab: 1);
      showMessage('Farmer added successfully!', Colors.green);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage('Could not add farmer: $e', Colors.red);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Same password rules and messages as registration
  String? checkPassword(String v) {
    if (v.isEmpty) return 'Please enter password';
    if (v.contains(' ')) return 'Space is not allowed';
    if (v.length < 8) return 'Minimum 8 characters required';
    if (!RegExp(r'[A-Z]').hasMatch(v)) {
      return 'At least one capital letter required';
    }
    if (!RegExp(r'[a-z]').hasMatch(v)) {
      return 'At least one small letter required';
    }
    if (!RegExp(r'[0-9]').hasMatch(v)) {
      return 'At least one number required';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(v)) {
      return 'At least one special character required';
    }
    return null;
  }

  OutlineInputBorder line(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget field(
      String label,
      IconData icon,
      TextEditingController controller,
      String? Function(String) check, {
        TextInputType? type,
        List<TextInputFormatter>? formatters,
        int maxLines = 1,
        bool isPassword = false,
        int? size,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        inputFormatters: formatters,
        maxLines: maxLines,
        obscureText: isPassword && hidePassword,
        maxLength: isPassword ? 16 : size,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: label,
          errorMaxLines: 2,
          helperText: isPassword
              ? '8-16 characters: A-Z, a-z, 0-9 ane @#\$ jeva chinh'
              : null,
          helperMaxLines: 2,
          prefixIcon: Icon(icon, color: green),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(hidePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined),
            onPressed: () =>
                setState(() => hidePassword = !hidePassword),
          )
              : null,
          filled: true,
          fillColor: const Color(0xffF4F8F6),
          enabledBorder: line(const Color(0xffE1ECE6)),
          focusedBorder: line(green, 1.6),
          errorBorder: line(Colors.red),
          focusedErrorBorder: line(Colors.red, 1.6),
        ),
        // password is checked without trim, so spaces are caught
        validator: (value) =>
            check(isPassword ? value ?? '' : value?.trim() ?? ''),
      ),
    );
  }

  Widget section(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              )),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget statusChip(String label, String value) {
    return Expanded(
      child: ChoiceChip(
        label: SizedBox(
          width: double.infinity,
          child: Text(label, textAlign: TextAlign.center),
        ),
        selected: status == value,
        showCheckmark: false,
        selectedColor: green,
        backgroundColor: const Color(0xffF4F8F6),
        labelStyle: TextStyle(
          color: status == value ? Colors.white : darkGreen,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => setState(() => status = value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F7F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                  12, MediaQuery.of(context).padding.top + 8, 12, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [darkGreen, green, Color(0xff19A84A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,

                    child: BackButton(color: Colors.white),
                  ),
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
                  const SizedBox(height: 12),
                  const Text('Add New Farmer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 4),
                  const Text('Fill the details to create an account',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    section('Personal Details', [
                      field('Full Name', Icons.person_outline, name,
                              (v) => v.isEmpty ? 'Please enter name' : null, size: 50),
                      field(
                        'Phone Number',
                        Icons.phone_outlined,
                        phone,
                            (v) => RegExp(r'^[6-9][0-9]{9}$').hasMatch(v)
                            ? null
                            : 'Enter a valid 10 digit mobile number',
                        type: TextInputType.phone,
                        formatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                          TextInputFormatter.withFunction(
                                  (oldValue, newValue) => newValue.text.isEmpty ||
                                  RegExp(r'^[6-9]').hasMatch(newValue.text)
                                  ? newValue
                                  : oldValue),
                        ],
                      ),
                      field('Address', Icons.location_on_outlined, address,
                              (v) => v.isEmpty ? 'Please enter address' : null,
                          maxLines: 3, size: 255),
                    ]),
                    section('Account Details', [
                      field(
                        'Email Address',
                        Icons.email_outlined,
                        email,
                            (v) => RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.com$')
                            .hasMatch(v)
                            ? null
                            : 'Enter a valid email with @ and .com',
                        type: TextInputType.emailAddress,
                        size: 50,
                        formatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                      ),
                      field('Password', Icons.lock_outline, password,
                          checkPassword,
                          isPassword: true),
                    ]),
                    section('Status', [
                      Row(children: [
                        statusChip('Active', '1'),
                        const SizedBox(width: 10),
                        statusChip('Inactive', '0'),
                      ]),
                      const SizedBox(height: 12),
                    ]),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : saveFarmer,
                        icon: isLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child:
                          CircularProgressIndicator(strokeWidth: 2),
                        )
                            : const Icon(Icons.check_circle_outline),
                        label: const Text('SAVE FARMER',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            )),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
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
