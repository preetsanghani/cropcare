
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'login.dart';
import 'registration.dart';
import 'admin.dart';
import 'farmers.dart';
import 'forgot_password.dart';
import 'farmer.dart';
import 'connected_devices.dart';
import 'alerts.dart';
import 'notification_settings.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  String role = prefs.getString('role') ?? '';

  Widget startPage;

  if (isLoggedIn && role == '1') {
    startPage = const aedminpage();
  } else if (isLoggedIn && role == '2') {
    startPage = const farmers();
  } else {
    startPage = const LoginPage();
  }

  runApp(CropCareApp(startPage: startPage));
}

class CropCareApp extends StatelessWidget {
  final Widget startPage;

  const CropCareApp({
    super.key,
    required this.startPage,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CropCare',

      home: startPage,

      routes: {
        '/login': (context) => const LoginPage(),
        '/registration': (context) => const RegistrationPage(),
        '/admin': (context) => const aedminpage(),
        '/farmers': (context) => const farmers(),
        '/forgot': (context) => const ForgotPasswordPage(),
        '/kheti': (context) => const FarmerRecords(),
        '/devices': (context) => const ConnectedDevices(),
        '/alerts': (context) => const AlertsPage(),
        '/notifications': (context) => const NotificationsPage(),
      },
    );
  }
}
