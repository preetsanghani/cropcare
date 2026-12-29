
import 'package:flutter/material.dart';

class ConnectedDevices extends StatefulWidget {
  const ConnectedDevices({super.key});

  @override
  State<ConnectedDevices> createState() =>
      _ConnectedDevicesState();
}

class _ConnectedDevicesState extends State<ConnectedDevices> {

  final List<Map<String, dynamic>> devices = [
    {
      'name': 'Soil Sensor - SS-114',
      'sn': 'SS114-001',
      'status': 'Online',
      'time': '2 mins ago',
      'icon': Icons.eco,
      'color': Colors.green,
    },
    {
      'name': 'Weather Station - WS-023',
      'sn': 'WS023-001',
      'status': 'Online',
      'time': '5 mins ago',
      'icon': Icons.cloud,
      'color': Colors.blue,
    },
    {
      'name': 'Irrigation Controller - IC-067',
      'sn': 'IC067-001',
      'status': 'Offline',
      'time': '1 hour ago',
      'icon': Icons.water_drop,
      'color': Colors.red,
    },
    {
      'name': 'Soil Sensor - SS-156',
      'sn': 'SS156-002',
      'status': 'Online',
      'time': '8 mins ago',
      'icon': Icons.eco,
      'color': Colors.green,
    },
    {
      'name': 'Weather Station - WS-034',
      'sn': 'WS034-002',
      'status': 'Online',
      'time': '12 mins ago',
      'icon': Icons.cloud,
      'color': Colors.blue,
    },
  ];

  String filter = 'All';

  @override
  Widget build(BuildContext context) {

    List<Map<String, dynamic>> filteredDevices =
    devices.where((d) {
      if (filter == 'All') return true;
      return d['status'] == filter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xffF5F9FC),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),

        child: Column(
          children: [

            // TITLE + FILTER

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Connected Devices',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff25364A),
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list,
                      color: Color(0xff25364A)),
                  onSelected: (value) {
                    setState(() {
                      filter = value;
                    });
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'All',
                      child: Text('All Devices'),
                    ),
                    PopupMenuItem(
                      value: 'Online',
                      child: Text('Online'),
                    ),
                    PopupMenuItem(
                      value: 'Offline',
                      child: Text('Offline'),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // SUMMARY CARDS

            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'Total Devices',
                    '186',
                    Icons.phone_android,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: summaryCard(
                    'Online',
                    '162',
                    Icons.sensors,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: summaryCard(
                    'Offline',
                    '24',
                    Icons.sensors_off,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // DEVICE LIST

            ...filteredDevices.map((device) {
              return deviceCard(device);
            }),

          ],
        ),
      ),
    );
  }

  // SUMMARY CARD

  Widget summaryCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffE8EFF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.blueGrey,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xff25364A),
            ),
          ),
        ],
      ),
    );
  }

  // DEVICE CARD

  Widget deviceCard(Map<String, dynamic> device) {

    bool isOnline = device['status'] == 'Online';

    Color color = device['color'];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xffE8EFF5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [

          // DEVICE ICON

          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              device['icon'],
              color: color,
              size: 32,
            ),
          ),

          const SizedBox(width: 13),

          // DEVICE INFORMATION

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  device['name'],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff25364A),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'SN: ${device['sn']}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),

                const SizedBox(height: 12),

                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 5,
                  children: [

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isOnline
                            ? Colors.green.withOpacity(0.12)
                            : Colors.red.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Text(
                        device['status'],
                        style: TextStyle(
                          color: isOnline
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),

                    Text(
                      'Last seen: ${device['time']}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ARROW

          IconButton(
            icon: const Icon(
              Icons.chevron_right,
              color: Color(0xff52677B),
              size: 25,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${device['name']} selected',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
