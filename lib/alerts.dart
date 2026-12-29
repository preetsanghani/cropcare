import 'package:flutter/material.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  // 'All', 'Critical', 'Warning', 'Info'
  String filter = 'All';

  final List<Map<String, dynamic>> alerts = [
    {
      'title': 'Soil Moisture Low',
      'sub': 'Field 3 • SS-114',
      'time': '2 min ago',
      'type': 'Critical',
      'icon': Icons.water_drop,
      'read': false,
    },
    {
      'title': 'Device Offline',
      'sub': 'Weather Station • WS-023',
      'time': '15 min ago',
      'type': 'Warning',
      'icon': Icons.warning_amber_rounded,
      'read': false,
    },
    {
      'title': 'Temperature High',
      'sub': 'Field 7 • Temp Sensor',
      'time': '32 min ago',
      'type': 'Warning',
      'icon': Icons.warning_amber_rounded,
      'read': false,
    },
    {
      'title': 'Battery Low',
      'sub': 'Irrigation Controller • IC-067',
      'time': '1 hour ago',
      'type': 'Info',
      'icon': Icons.info_outline,
      'read': true,
    },
    {
      'title': 'Unexpected Reading',
      'sub': 'Soil Sensor • SS-156',
      'time': '2 hours ago',
      'type': 'Critical',
      'icon': Icons.water_drop,
      'read': true,
    },
    {
      'title': 'Network Issue',
      'sub': 'Gateway • GW-012',
      'time': '3 hours ago',
      'type': 'Warning',
      'icon': Icons.warning_amber_rounded,
      'read': true,
    },
  ];

  // ---------------- COLORS ----------------

  Color colorOf(String type) {
    switch (type) {
      case 'Critical':
        return const Color(0xffD32F2F);
      case 'Warning':
        return const Color(0xffF57C00);
      default:
        return const Color(0xff1976D2);
    }
  }

  int countOf(String type) {
    if (type == 'All') return alerts.length;
    return alerts.where((a) => a['type'] == type).length;
  }

  void markAllRead() {
    setState(() {
      for (final a in alerts) {
        a['read'] = true;
      }
    });
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    final list = alerts.where((a) {
      if (filter == 'All') return true;
      return a['type'] == filter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xffF5F8FA),
      body: Column(
        children: [
          // TITLE + MARK ALL READ
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'System Alerts',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff25364A),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: markAllRead,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: const Text('Mark all read'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xff087D50),
                  ),
                ),
              ],
            ),
          ),

          // FILTER TABS
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
            child: Row(
              children: [
                tabButton('All', const Color(0xff087D50)),
                tabButton('Critical', colorOf('Critical')),
                tabButton('Warning', colorOf('Warning')),
                tabButton('Info', colorOf('Info')),
              ],
            ),
          ),

          // ALERT LIST
          Expanded(
            child: list.isEmpty
                ? const Center(
              child: Text(
                'No alerts found',
                style: TextStyle(color: Colors.blueGrey),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              itemCount: list.length,
              itemBuilder: (context, index) => alertCard(list[index]),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- FILTER TAB ----------------

  Widget tabButton(String type, Color color) {
    final selected = filter == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => filter = type),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Center(
            child: Text(
              '$type (${countOf(type)})',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- ALERT CARD ----------------

  Widget alertCard(Map<String, dynamic> alert) {
    final Color color = colorOf(alert['type']);
    final bool isRead = alert['read'] == true;

    return GestureDetector(
      onTap: () {
        setState(() => alert['read'] = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${alert['title']} selected')),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xffF3FAF6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xffE8EFF5)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ICON
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(alert['icon'], color: color, size: 24),
            ),

            const SizedBox(width: 12),

            // TEXTS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          alert['title'],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                            isRead ? FontWeight.w600 : FontWeight.bold,
                            color: const Color(0xff25364A),
                          ),
                        ),
                      ),
                      if (!isRead) ...[
                        const SizedBox(width: 6),
                        Container(
                          height: 8,
                          width: 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert['sub'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    alert['time'],
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // BADGE
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                alert['type'],
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
