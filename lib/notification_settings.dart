
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() =>
      _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final Color green = const Color(0xff0B7A3B);

  String selectedFilter = 'All';

  List<Map<String, dynamic>> notifications = [];
  StreamSubscription<DatabaseEvent>? sub;

  // DD: alert_type 1 Soil, 2 Temperature, 3 Water, 4 Security
  static const types = {
    '1': ['Soil', 'Soil Moisture Alert', Icons.grass],
    '2': ['Temp', 'Temperature Alert', Icons.thermostat],
    '3': ['Water', 'Water Level Alert', Icons.water_drop],
    '4': ['Security', 'Security Alert', Icons.security],
  };

  @override
  void initState() {
    super.initState();
    sub = FirebaseDatabase.instance.ref('alerts').onValue.listen((event) {
      final loaded = <Map<String, dynamic>>[];
      for (final a in event.snapshot.children) {
        final data = a.value as Map;
        final t = types['${data['alert_type']}'];
        if (t == null) continue;
        loaded.add({
          'type': t[0],
          'title': t[1],
          'icon': t[2],
          'message': '${data['message']}',
          'time': '${data['timestamp']}'.split('.').first.replaceFirst('T', ' '),
          'read': false,
        });
      }
      setState(() => notifications = loaded.reversed.toList());
    });
  }

  @override
  void dispose() {
    sub?.cancel();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'All') {
      return notifications;
    }

    if (selectedFilter == 'Unread') {
      return notifications.where((n) => !n['read']).toList();
    }

    return notifications
        .where((n) => n['type'] == selectedFilter)
        .toList();
  }

  int get unreadCount =>
      notifications.where((n) => !n['read']).length;

  Color getTypeColor(String type) {
    switch (type) {
      case 'Security':
        return Colors.red;
      case 'Temp':
        return Colors.orange;
      default:
        return green;
    }
  }

  void markAsRead(int index) {
    setState(() {
      notifications[index]['read'] = true;
    });
  }

  void markAllAsRead() {
    setState(() {
      for (var notification in notifications) {
        notification['read'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
      ),
    );
  }

  void deleteNotification(int index) {
    setState(() {
      notifications.removeAt(index);
    });
  }

  void clearAll() {
    if (notifications.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Notifications?'),
        content: const Text(
          'Are you sure you want to delete all notifications?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                notifications.clear();
              });
              Navigator.pop(context);
            },
            child: const Text(
              'Clear All',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5FAF6),

      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xff075E2F),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: 'Clear All',
            onPressed: clearAll,
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),

      body: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xff075E2F),
                  Color(0xff19A84A),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_active,
                  color: Colors.white,
                  size: 42,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$unreadCount unread notifications',
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    '$unreadCount',
                    style: TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // FILTERS
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                'All',
                'Unread',
                'Soil',
                'Temp',
                'Water',
                'Security',
              ].map((filter) {
                final selected = selectedFilter == filter;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: green,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : green,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // MARK ALL AS READ
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: unreadCount == 0 ? null : markAllAsRead,
              icon: const Icon(Icons.done_all),
              label: const Text('Mark all as read'),
            ),
          ),

          // NOTIFICATION LIST
          Expanded(
            child: filteredNotifications.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 65,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No notifications found',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: filteredNotifications.length,
              itemBuilder: (context, index) {
                final item = filteredNotifications[index];
                final type = item['type'] as String;
                final color = getTypeColor(type);

                return Card(
                  elevation: 2,
                  color: item['read']
                      ? Colors.white
                      : const Color(0xffEAF5ED),
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: color.withOpacity(0.12),
                          child: Icon(
                            item['icon'],
                            color: color,
                            size: 25,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['title'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  if (!item['read'])
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 7),

                              Text(
                                item['message'],
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  Text(
                                    item['time'],
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    type,
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 5),

                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.end,
                                children: [
                                  if (!item['read'])
                                    TextButton(
                                      onPressed: () {
                                        final actualIndex =
                                        notifications.indexOf(item);
                                        markAsRead(actualIndex);
                                      },
                                      child: const Text('Mark Read'),
                                    ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    onPressed: () {
                                      final actualIndex =
                                      notifications.indexOf(item);
                                      deleteNotification(actualIndex);
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
