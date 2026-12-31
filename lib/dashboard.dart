import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

// Dashboard: count cards ane recent activities
class Dashboard extends StatefulWidget {
  final String name;
  final void Function(int tab) onOpenTab;
  const Dashboard({super.key, required this.name, required this.onOpenTab});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String get adminName => widget.name;
  void openTab(int tab) => widget.onOpenTab(tab);

  // =====================================================
  // DASHBOARD BODY
  // =====================================================

  @override
  Widget build(BuildContext context) {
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
                        "Farms",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      StreamBuilder<DatabaseEvent>(
                        stream:
                        FirebaseDatabase.instance.ref('farms').onValue,
                        builder: (context, snapshot) => Text(
                          '${snapshot.data?.snapshot.children.length ?? 0} farms added',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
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
                    'devices', (data) => data['status'] == '1'),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: countCard(Icons.sensors_off, "Inactive Devices", Colors.orange,
                    'devices', (data) => data['status'] != '1'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: countCard(Icons.error_outline, "Open Complaints", Colors.red,
                    'help_support', (data) => data['status'] != '1'),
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
                child: countCard(Icons.agriculture, "Total Farms", Colors.teal,
                    'farms', (data) => true),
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

          activityList(4),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // =====================================================
  // RECENT ACTIVITIES
  // =====================================================

  // Sauthi navi activity upar dekhay
  Widget activityList(int limit, {VoidCallback? onSelect}) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance
          .ref('activities')
          .limitToLast(limit)
          .onValue,
      builder: (context, snapshot) {
        final list = snapshot.data?.snapshot.children.toList() ?? [];
        if (list.isEmpty) return const Text('No activity yet');

        return Column(
          children: [
            for (final item in list.reversed)
              tapCard(item.value as Map, onSelect),
          ],
        );
      },
    );
  }

  Widget tapCard(Map data, VoidCallback? onSelect) {
    final time = DateTime.fromMillisecondsSinceEpoch(data['time'] as int? ?? 0);
    final minute = time.minute.toString().padLeft(2, '0');
    final tab = data['tab'] as int? ?? 0;

    return InkWell(
      onTap: tab == 0
          ? null
          : () {
        onSelect?.call();
        openTab(tab);
      },
      child: activityCard(
        icon: tab == 1
            ? Icons.person
            : tab == 2
            ? Icons.sensors
            : Icons.check_circle_outline,
        title: '${data['title']}',
        subtitle:
        '${data['detail']}  •  ${time.day}/${time.month} ${time.hour}:$minute',
        color: tab == 2 ? Colors.blue : Colors.green,
      ),
    );
  }

  void showAllActivities() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(title: const Text("All Activities")),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              activityList(50, onSelect: () => Navigator.pop(pageContext)),
            ],
          ),
        ),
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
}
