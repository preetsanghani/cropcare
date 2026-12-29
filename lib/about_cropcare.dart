import 'package:flutter/material.dart';

class AboutCropCarePage extends StatelessWidget {
  const AboutCropCarePage({super.key});

  static const Color green = Color(0xff0B7A3B);
  static const Color darkGreen = Color(0xff075E2F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5FAF6),
      appBar: AppBar(
        title: const Text('About CropCare'),
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // LOGO + NAME
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [darkGreen, Color(0xff19A84A)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Container(
                  height: 90,
                  width: 90,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.asset(
                    'assets/cropcarelogo.png',
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.eco, size: 55, color: green),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'CropCare',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Smart care for every crop',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          heading('About the app'),
          const Text(
            'CropCare is a smart farming app that helps farmers and admins '
                'keep track of farms, devices and alerts in one place, so that '
                'crop problems can be noticed early.',
            style: TextStyle(height: 1.5),
          ),

          heading('Our mission'),
          const Text(
            'To make farming easier, save water and support healthy crops '
                'through simple technology.',
            style: TextStyle(height: 1.5),
          ),

          heading('Features'),
          item(Icons.people, 'Farmer records',
              'View and search farmer details'),
          item(Icons.sensors, 'Connected devices',
              'See which devices are online or offline'),
          item(Icons.warning_amber_rounded, 'Alerts',
              'Soil moisture, temperature and device alerts'),
          item(Icons.support_agent, 'Help and support',
              'Send your questions to our team'),

          heading('Contact us'),
          item(Icons.email, 'Email', 'pritsanghani12@gmail.com'),
          item(Icons.phone, 'Phone', '+91 9583282104'),

          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Version 1.0.0\n© 2026 CropCare',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: darkGreen,
        ),
      ),
    );
  }

  Widget item(IconData icon, String title, String subtitle) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}
