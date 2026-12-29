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
import 'records.dart';
import 'complaints.dart';
import 'package:firebase_database/firebase_database.dart';

class aedminpage extends StatefulWidget {
  const aedminpage({super.key});

  @override
  State<aedminpage> createState() => _aedminpageState();
}

class _aedminpageState extends State<aedminpage> {
  int selectedIndex = 0;
  String adminName = 'Admin';
  String adminEmail = 'admin@cropcare.com';

  @override
  void initState() {
    super.initState();
    loadAdmin();
  }

  // Profile Settings ma save karelu naam vancho
  Future<void> loadAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      adminName = prefs.getString('admin_name') ?? 'Admin';
      adminEmail = prefs.getString('admin_email') ?? 'admin@cropcare.com';
    });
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
                      Text(adminName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(adminEmail,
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
            moreBody(), // 4 More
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

          Text(adminName,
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
                child: countCard(Icons.groups, "Total Farmers", Colors.green,
                    'registeration', (data) => data['role'].toString() == '2'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: countCard(Icons.devices, "Active Devices", Colors.blue,
                    'devices', (data) => data['status'] == 'Online'),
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
                child: countCard(Icons.error_outline, "Open Complaints", Colors.red,
                    'help_support', (data) => data['status'] != 'resolved'),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: countCard(Icons.chat_bubble_outline, "Total Inquiries", Colors.purple,
                    'inquiries', (data) => true),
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
              TextButton(
                onPressed: showAllActivities,
                child: Text(
                  "View All",
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ...activities(),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // =====================================================
  // RECENT ACTIVITIES
  // =====================================================

  // Push keys are in time order, so the last farmer is the newest
  final farmerStream =
      FirebaseDatabase.instance.ref('registeration').onValue;

  List<Widget> activities({VoidCallback? onSelect}) {
    void go(int tab) {
      onSelect?.call();
      openTab(tab);
    }

    return [
      StreamBuilder<DatabaseEvent>(
        stream: onSelect == null
            ? farmerStream
            : FirebaseDatabase.instance.ref('registeration').onValue,
        builder: (context, snapshot) {
          String name = 'No farmer yet';
          final children = snapshot.data?.snapshot.children ?? [];
          for (final child in children) {
            final value = child.value;
            if (value is Map && value['role'].toString() == '2') {
              name = (value['name'] ?? '').toString();
            }
          }
          return tapCard(
            Icons.person_add_alt_1,
            "New farmer registered",
            name,
            Colors.green,
                () => go(1),
          );
        },
      ),
      tapCard(Icons.warning_amber, "Device offline alert",
          "Soil Sensor #54 • 12 mins ago", Colors.red, () => go(3)),
      tapCard(Icons.check_circle_outline, "Complaint resolved",
          "Farmer #256 • 28 mins ago", Colors.green, () {
            showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text("Complaint resolved"),
                content: const Text("Farmer #256\n28 mins ago"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text("Close"),
                  ),
                ],
              ),
            );
          }),
      tapCard(Icons.water_drop_outlined, "Water level updated",
          "Farm #102 • 35 mins ago", Colors.blue, () => go(2)),
    ];
  }

  Widget tapCard(IconData icon, String title, String subtitle, Color color,
      VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: activityCard(
          icon: icon, title: title, subtitle: subtitle, color: color),
    );
  }

  void openTab(int tab) => setState(() => selectedIndex = tab);

  void showAllActivities() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(title: const Text("All Activities")),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: activities(onSelect: () => Navigator.pop(pageContext)),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // MORE BODY (Quick Management)
  // =====================================================

  Widget moreBody() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          "Quick Management",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        moreItem(Icons.people, "Farmers", "View and manage farmers",
            Colors.green, 1),
        moreItem(Icons.sensors, "IoT Devices", "Check connected devices",
            Colors.blue, 2),
        moreItem(Icons.notifications, "Alerts", "See system alerts",
            Colors.orange, 3),
        pageItem(Icons.report_problem, "Complaints", const ComplaintsPage()),
        pageItem(
            Icons.chat,
            "Inquiries",
            const RecordPage(
                title: 'Inquiries',
                node: 'inquiries',
                fields: ['Name', 'Question', 'Reply'])),
        pageItem(
            Icons.star,
            "Feedback",
            const RecordPage(
                title: 'Feedback',
                node: 'feedback',
                fields: ['Name', 'Rating (1-5)', 'Message'])),
        pageItem(
            Icons.eco,
            "Crop Tips",
            const RecordPage(
                title: 'Crop Tips',
                node: 'crop_tips',
                fields: ['Crop', 'Tip'])),
        pageItem(
            Icons.agriculture,
            "Farms",
            const RecordPage(
                title: 'Farms',
                node: 'farms',
                fields: ['Farm name', 'Farmer', 'Location', 'Area'])),
        pageItem(
            Icons.grass,
            "Crop Records",
            const RecordPage(
                title: 'Crop Records',
                node: 'crop_records',
                fields: ['Crop', 'Farm', 'Market price', 'Yield'])),
      ],
    );
  }

  // Click karta navu page khole
  Widget pageItem(IconData icon, String title, Widget page) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 15),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    );
  }

  Widget moreItem(
      IconData icon, String title, String subtitle, Color color, int tab) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 15),
        onTap: () => setState(() => selectedIndex = tab),
      ),
    );
  }

  // =====================================================
  // STAT CARD
  // =====================================================

  // Firebase mathi ginti kari ne card batave
  Widget countCard(IconData icon, String title, Color color, String node,
      bool Function(Map data) match) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref(node).onValue,
      builder: (context, snapshot) {
        final count = (snapshot.data?.snapshot.children ?? <DataSnapshot>[])
            .where((c) => c.value is Map && match(c.value as Map))
            .length;
        return statCard(
            icon: icon, title: title, value: '$count', color: color);
      },
    );
  }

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