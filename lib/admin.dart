import 'package:flutter/material.dart';
import 'farmer.dart';
import 'connected_devices.dart';
import 'alerts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_settings.dart';
import 'change_password.dart';
import 'notification_settings.dart';
import 'help_support.dart';
import 'about_cropcare.dart';
import 'logout.dart';

class aedminpage extends StatefulWidget {
  const aedminpage({super.key});

  @override
  State<aedminpage> createState() => _aedminpageState();
}

class _aedminpageState extends State<aedminpage> {
  int selectedIndex = 0;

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
                height: 45,
                width: 45,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(1.0),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    'assets/cropcarelogo.png',
                    fit: BoxFit.contain,
                  ),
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
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context)=>const NotificationsPage(),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 29,
              ),
            ),
            IconButton(
              onPressed: () {},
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

        drawer: Drawer(
          width: 320,
          child: SafeArea(
            child: Column(
              children: [
                // PROFILE HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      image: NetworkImage(
                        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_lWyTwmv0ydNFsEN1EwsbyJ1j1ghEvmfDCMjRnDfrEA&s=10",
                      ),
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(25),
                      bottomRight: Radius.circular(25),
                    ),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          size: 70,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Admin",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "admin@cropcare.com",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: Colors.green,
                            ),
                            SizedBox(width: 5),
                            Text(
                              "Online",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                drawerItem(
                  icon: Icons.person_outline,
                  title: "Profile Settings",
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileSettingsPage(),
                      ),
                    );
                  },
                ),
                drawerItem(
                  icon: Icons.lock_outline,
                  title: "Change Password",
                  onTap: () { Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChangePasswordPage(),
                    ),
                  );
                  },
                ),
                drawerItem(
                  icon: Icons.notifications_none,
                  title: "Notification Settings",
                  onTap: () {Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context)=>const NotificationsPage(),
                      ),
                    );
                  },
                ),
                drawerItem(
                  icon: Icons.help_outline,
                  title: "Help & Support",
                  onTap: () {
                    Navigator.pop(context);
                    
                    Navigator.push(
                        context,
                        MaterialPageRoute(builder:(context)=> const HelpSupportPage(),
                        ),
                    );
                  },
                ),
                drawerItem(
                  icon: Icons.info_outline,
                  title: "About CropCare",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutCropCarePage(),
                      ),
                    );
                  },
                ),

                const Spacer(),

                Padding(
                  padding: const EdgeInsets.all(15),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(

                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();

                        await prefs.clear();

                        if (!context.mounted) return;

                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                              (route) => false,
                        );
                      },

                      icon: const Icon(Icons.logout),
                      label: const Text(
                        "Logout",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // =====================================================
        // BODY (tab pramane badlay)
        // =====================================================

        body: IndexedStack(
          index: selectedIndex,
          children: [
            dashboardBody(), // 0 Dashboard
            const FarmerRecords(), // 1 Farmers
            const ConnectedDevices(), // 2 Devices
            const AlertsPage(), // 3 Alerts
            const Center(child: Text('More')), // 4 More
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

  // =====================================================
  // DASHBOARD BODY
  // =====================================================

  Widget dashboardBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GREETING
          Text(
            "Good Morning,",
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 3),

          const Text(
            "Admin",
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            "Manage your agricultural ecosystem",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 15),

          // HEALTHY FARM CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xffE8F7E8),
                  Color(0xffF4FBF4),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.green.shade100,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.eco,
                    color: Colors.green.shade700,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Healthy Farms",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "Stronger Future",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 15,
                  color: Colors.green,
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // STATISTICS
          Row(
            children: [
              Expanded(
                child: statCard(
                  icon: Icons.groups,
                  title: "Total Farmers",
                  value: "248",
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statCard(
                  icon: Icons.devices,
                  title: "Active Devices",
                  value: "186",
                  color: Colors.blue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: statCard(
                  icon: Icons.warning_amber,
                  title: "Pending Alerts",
                  value: "12",
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statCard(
                  icon: Icons.error_outline,
                  title: "Open Complaints",
                  value: "07",
                  color: Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: statCard(
                  icon: Icons.chat_bubble_outline,
                  title: "Total Inquiries",
                  value: "15",
                  color: Colors.purple,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statCard(
                  icon: Icons.settings,
                  title: "System Uptime",
                  value: "99.2%",
                  color: Colors.teal,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // RECENT ACTIVITIES
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recent Activities",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "View All",
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          activityCard(
            icon: Icons.person_add_alt_1,
            title: "New farmer registered",
            subtitle: "Rajesh Patel • 2 mins ago",
            color: Colors.green,
          ),

          activityCard(
            icon: Icons.warning_amber,
            title: "Device offline alert",
            subtitle: "Soil Sensor #54 • 12 mins ago",
            color: Colors.red,
          ),

          activityCard(
            icon: Icons.check_circle_outline,
            title: "Complaint resolved",
            subtitle: "Farmer #256 • 28 mins ago",
            color: Colors.green,
          ),

          activityCard(
            icon: Icons.water_drop_outlined,
            title: "Water level updated",
            subtitle: "Farm #102 • 35 mins ago",
            color: Colors.blue,
          ),

          const SizedBox(height: 20),

          // QUICK MANAGEMENT
          const Text(
            "Quick Management",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: quickButton(
                  icon: Icons.people,
                  title: "Farmers",
                  color: Colors.green,
                  onTap: () => setState(() => selectedIndex = 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: quickButton(
                  icon: Icons.sensors,
                  title: "IoT Devices",
                  color: Colors.blue,
                  onTap: () => setState(() => selectedIndex = 2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: quickButton(
                  icon: Icons.notifications,
                  title: "Alerts",
                  color: Colors.orange,
                  onTap: () => setState(() => selectedIndex = 3),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // =====================================================
  // STAT CARD
  // =====================================================

  Widget statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // ACTIVITY CARD
  // =====================================================

  Widget activityCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade100,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 13,
            color: Colors.grey,
          ),
        ],
      ),
    );
  }

  // =====================================================
  // QUICK BUTTON
  // =====================================================

  Widget quickButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 7,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 25,
            ),
            const SizedBox(height: 7),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // DRAWER ITEM
  // =====================================================

  Widget drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: Colors.green.shade700,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 15,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}