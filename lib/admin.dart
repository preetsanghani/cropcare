import 'package:flutter/material.dart';
import 'farmer.dart';
import 'admin_drawer.dart';
import 'dashboard.dart';
import 'more_page.dart';
import 'connected_devices.dart';
import 'alerts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_settings.dart';
import 'notification_settings.dart';
import 'package:firebase_database/firebase_database.dart';

class aedminpage extends StatefulWidget {
  const aedminpage({super.key});

  @override
  State<aedminpage> createState() => _aedminpageState();
}

class _aedminpageState extends State<aedminpage> {
  int selectedIndex = 0;
  String adminName = '';
  String adminEmail = '';

  @override
  void initState() {
    super.initState();
    loadAdmin();
  }

  // Je email thi login karyu, teno data Firebase mathi lavo
  Future<void> loadAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';
    final users = await FirebaseDatabase.instance.ref('registeration').get();
    if (!mounted) return;

    for (final user in users.children) {
      final data = user.value as Map;
      if ('${data['email']}'.toLowerCase() == email) {
        setState(() {
          adminName = '${data['name']}';
          adminEmail = '${data['email']}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Dashboard par hoy to app band thay, bija tab par hoy to Dashboard par jaay
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() => selectedIndex = 0);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xffF7FAF7),

        // =====================================================
        // APP BAR
        // =====================================================

        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),

          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff075E2F),
                  Color(0xff0B7A3B),
                  Color(0xff19A84A),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          title: Row(
            children: [
              Container(
                height: 50,
                width: 50,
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
              const SizedBox(width: 8),
              const Text(
                "CropCare",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                );
              },
              icon: const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 29,
              ),
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileSettingsPage()),
                ).then((_) => loadAdmin());
              },
              icon: const Icon(
                Icons.person_outline,
                color: Colors.white,
                size: 29,
              ),
            ),
            const SizedBox(width: 5),
          ],
        ),

        // =====================================================
        // DRAWER
        // =====================================================

        drawer: AdminDrawer(name: adminName, email: adminEmail),

        body: IndexedStack(
          index: selectedIndex,
          children: [
            Dashboard(name: adminName, onOpenTab: openTab), // 0 Dashboard
            const FarmerRecords(), // 1 Farmers
            const ConnectedDevices(), // 2 Devices
            const AlertsPage(), // 3 Alerts
            MorePage(onOpenTab: openTab), // 4 More
          ],
        ),

        // =====================================================
        // BOTTOM NAVIGATION
        // =====================================================

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          selectedItemColor: Colors.green.shade700,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: "Dashboard",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: "Farmers",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.devices_other),
              activeIcon: Icon(Icons.devices),
              label: "Devices",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.warning_amber_outlined),
              activeIcon: Icon(Icons.warning),
              label: "Alerts",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz),
              label: "More",
            ),
          ],
        ),
      ),
    );
  }

  void openTab(int tab) => setState(() => selectedIndex = tab);
}
