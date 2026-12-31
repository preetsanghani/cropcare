import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'activity_log.dart';

const green = Color(0xff087D50);
final devicesRef = FirebaseDatabase.instance.ref('devices'); // DEVICE table
final assignRef = FirebaseDatabase.instance.ref('assign_device'); // ASSIGN table

// Device na 6 part (doc no HARDWARE tab)
const allParts = [
  'ESP8266',
  'Soil Moisture Sensor',
  'DHT11',
  'Water Level Sensor',
  'PIR Motion Sensor',
  'Buzzer',
];

// Darek part no icon
const partIcons = {
  'ESP8266': Icons.memory,
  'Soil Moisture Sensor': Icons.grass,
  'DHT11': Icons.thermostat,
  'Water Level Sensor': Icons.water_drop,
  'PIR Motion Sensor': Icons.directions_walk,
  'Buzzer': Icons.volume_up,
};

const headerGradient = LinearGradient(
  colors: [Color(0xff064E3B), green, Color(0xff19A84A)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ================= DEVICE NI LIST =================
class ConnectedDevices extends StatelessWidget {
  const ConnectedDevices({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F7F5),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: green,
        foregroundColor: Colors.white,
        onPressed: () => addDevice(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Device'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: devicesRef.onValue,
        builder: (context, snapshot) {
          final list = snapshot.data?.snapshot.children.toList() ?? [];
          final active = list
              .where((d) => (d.value as Map)['status'] == 'Active')
              .length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
            children: [
              // Upar no summary banner
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  gradient: headerGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(children: [
                  count('Total', list.length),
                  count('Active', active),
                  count('Inactive', list.length - active),
                ]),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty) const Center(child: Text('No devices yet')),
              for (final d in list) deviceCard(context, d),
            ],
          );
        },
      ),
    );
  }

  Widget count(String label, int value) {
    return Expanded(
      child: Column(children: [
        Text('$value',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ]),
    );
  }

  Widget deviceCard(BuildContext context, DataSnapshot device) {
    final data = device.value as Map;
    final active = data['status'] == 'Active';
    final color = active ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                gradient: headerGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.sensors, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${data['name']}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('Farmer: ${data['farmerName']}',
                      style: const TextStyle(color: Colors.blueGrey)),
                ],
              ),
            ),
            // Status pill
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(active ? '● Active' : '● Inactive',
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          ]),
          const Divider(height: 26),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in allParts)
                Chip(
                  avatar: Icon(partIcons[p], size: 16, color: green),
                  label: Text('$p', style: const TextStyle(fontSize: 11)),
                  backgroundColor: const Color(0xffF0F7F3),
                  side: BorderSide.none,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: green, foregroundColor: Colors.white),
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => AssignForm(device: device),
                ),
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Assign'),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () {
                logActivity('Device deleted', '${data['name']}', tab: 2);
                device.ref.remove();
                assignRef.child(device.key!).remove();
              },
            ),
          ]),
        ],
      ),
    );
  }

  void addDevice(BuildContext context) {
    String name = '';

    showDialog(
      context: context,
      builder: (box) => AlertDialog(
        title: const Text('Add Device'),
        content: TextField(
          decoration: const InputDecoration(labelText: 'Device name'),
          onChanged: (value) => name = value.trim(),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(box), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (name.isEmpty) return;
              devicesRef.push().set({
                'name': name,
                'status': 'Inactive', // assign thay tyare Active
                'farmerName': 'Not assigned',
                'timestamp': DateTime.now().toIso8601String(),
              });
              logActivity('Device added', name, tab: 2);
              Navigator.pop(box);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ================= ASSIGN FORM =================
class AssignForm extends StatefulWidget {
  final DataSnapshot device;
  const AssignForm({super.key, required this.device});

  @override
  State<AssignForm> createState() => _AssignFormState();
}

class _AssignFormState extends State<AssignForm> {
  Map<String, String> farmers = {}; // id : naam
  String? farmerId;
  String type = 'Permanent';

  @override
  void initState() {
    super.initState();
    final old = widget.device.value as Map;
    type = '${old['type'] ?? 'Permanent'}';
    loadFarmers(old['farmerId']?.toString());
  }

  Future<void> loadFarmers(String? oldId) async {
    final users = await FirebaseDatabase.instance.ref('registeration').get();
    if (!mounted) return;
    setState(() {
      for (final u in users.children) {
        final data = u.value as Map;
        if ('${data['role']}' == '2') farmers[u.key!] = '${data['name']}';
      }
      if (farmers.containsKey(oldId)) farmerId = oldId;
    });
  }

  void save() {
    final data = {
      'farmerId': farmerId,
      'farmerName': farmers[farmerId],
      'status': 'Active',
      'type': type,
    };
    widget.device.ref.update(data);
    // Doc na ASSIGN DEVICE table pramane
    assignRef.child(widget.device.key!).set({
      ...data,
      'deviceId': widget.device.key,
      'timestamp': DateTime.now().toIso8601String(),
    });
    logActivity('Device assigned',
        '${widget.device.child('name').value} - ${farmers[farmerId]}',
        tab: 2);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text('Assign Device',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          DropdownButton<String>(
            isExpanded: true,
            hint: const Text('Select farmer'),
            value: farmerId,
            items: [
              for (final f in farmers.entries)
                DropdownMenuItem(value: f.key, child: Text(f.value)),
            ],
            onChanged: (value) => setState(() => farmerId = value),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final t in ['Permanent', 'Temporary'])
                ChoiceChip(
                  label: Text(t),
                  selected: type == t,
                  onSelected: (_) => setState(() => type = t),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: farmerId == null ? null : save,
              child: const Text('SAVE'),
            ),
          ),
        ],
      ),
    );
  }
}
