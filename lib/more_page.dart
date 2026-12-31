import 'package:flutter/material.dart';
import 'records.dart';
import 'complaints.dart';

// More tab: Quick Management
class MorePage extends StatefulWidget {
  final void Function(int tab) onOpenTab;
  const MorePage({super.key, required this.onOpenTab});

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  void openTab(int tab) => widget.onOpenTab(tab);

  // =====================================================
  // MORE BODY (Quick Management)
  // =====================================================

  @override
  Widget build(BuildContext context) {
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
                fields: ['subject', 'user_id', 'message', 'reply'])),
        pageItem(
            Icons.star,
            "Feedback",
            const RecordPage(
                title: 'Feedback',
                node: 'feedback',
                fields: ['rating', 'user_id', 'review'])),
        pageItem(
            Icons.eco,
            "Crop Tips",
            const RecordPage(
                title: 'Crop Tips',
                node: 'crop_tips',
                fields: ['title', 'description', 'category', 'image', 'status'])),
        pageItem(
            Icons.agriculture,
            "Farms",
            const RecordPage(
                title: 'Farms',
                node: 'farms',
                fields: ['farm_name', 'u_id', 'location', 'area', 'status'])),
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
        onTap: () => openTab(tab),
      ),
    );
  }
}
