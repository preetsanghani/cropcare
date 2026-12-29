
import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() =>
      _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final Color green = const Color(0xff0B7A3B);

  String selectedFilter = 'All';

  List<Map<String, dynamic>> notifications = [
    {
      'title': 'High Temperature Alert',
      'message': 'Farm temperature has reached 42°C.',
      'time': 'Just now',
      'type': 'Critical',
      'icon': Icons.thermostat,
      'read': false,
    },
    {
      'title': 'Low Soil Moisture',
      'message': 'Soil moisture is below the required level.',
      'time': '10 min ago',
      'type': 'Warning',
      'icon': Icons.water_drop,
      'read': false,
    },
    {
      'title': 'Water Tank Full',
      'message': 'Your water tank is completely full.',
      'time': '30 min ago',
      'type': 'Info',
      'icon': Icons.water,
      'read': true,
    },
    {
      'title': 'New Farmer Registered',
      'message': 'A new farmer has registered successfully.',
      'time': '1 hour ago',
      'type': 'Info',
      'icon': Icons.person_add,
      'read': true,
    },
    {
      'title': 'Device Disconnected',
      'message': 'Farm monitoring device is disconnected.',
      'time': '2 hours ago',
      'type': 'Critical',
      'icon': Icons.sensors_off,
      'read': false,
    },
  ];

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
      case 'Critical':
        return Colors.red;
      case 'Warning':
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
                'Critical',
                'Warning',
                'Info',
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
