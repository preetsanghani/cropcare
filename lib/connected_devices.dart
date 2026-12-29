import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

const green = Color(0xff087D50);

// Firebase ma badha device ahiya save thay che
final devicesRef = FirebaseDatabase.instance.ref('devices');

// ================= PART 1 : DEVICE LIST =================
class ConnectedDevices extends StatelessWidget {
  const ConnectedDevices({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F9FC),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: green,
        foregroundColor: Colors.white,
        onPressed: () => openForm(context, null), // null = navu device
        icon: const Icon(Icons.add),
        label: const Text('Add Device'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: devicesRef.onValue, // data badlay etle screen update thay
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final devices = snapshot.data!.snapshot.children.toList();
          if (devices.isEmpty) {
            return const Center(child: Text('No devices yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: devices.length,
            itemBuilder: (context, i) => deviceCard(context, devices[i]),
          );
        },
      ),
    );
  }

  // Ek device no card
  Widget deviceCard(BuildContext context, DataSnapshot device) {
    final data = device.value as Map;
    final color = data['status'] == 'Online' ? Colors.green : Colors.red;

    return Card(
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(Icons.sensors, color: color),
        ),
        title: Text('${data['name']}'),
        subtitle: Text(
            'SN: ${data['sn']}\nFarmer: ${data['farmerName']}\n${data['status']}'),
        // Pencil = Update / Assign
        onTap: () => openForm(context, device),
        // Dustbin = Delete
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => deleteDevice(context, device),
        ),
      ),
    );
  }

  // Delete karta pehla puchhe
  void deleteDevice(BuildContext context, DataSnapshot device) {
    showDialog(
      context: context,
      builder: (box) => AlertDialog(
        title: const Text('Delete this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(box),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              device.ref.remove();
              Navigator.pop(box);
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  // Niche thi upar aavtu form kholo
  void openForm(BuildContext context, DataSnapshot? device) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // keyboard aave to form upar jaay
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (_) => DeviceForm(device: device),
    );
  }
}

// ================= PART 2 : ADD / EDIT FORM =================
class DeviceForm extends StatefulWidget {
  final DataSnapshot? device;
  const DeviceForm({super.key, this.device});

  @override
  State<DeviceForm> createState() => _DeviceFormState();
}

class _DeviceFormState extends State<DeviceForm> {
  final name = TextEditingController();
  final sn = TextEditingController();
  bool online = true;
  String farmerId = '';
  Map<String, String> farmers = {}; // id : naam

  // Form khule tyare aa ek vaar chale
  @override
  void initState() {
    super.initState();

    // Edit hoy to juno data box ma bharo
    if (widget.device != null) {
      final data = widget.device!.value as Map;
      name.text = '${data['name']}';
      sn.text = '${data['sn']}';
      online = data['status'] == 'Online';
      farmerId = '${data['farmerId']}';
    }
    loadFarmers();
  }

  // Assign mate farmers ni yaadi lavo (role 2 = farmer)
  Future<void> loadFarmers() async {
    final users = await FirebaseDatabase.instance.ref('registeration').get();
    if (!mounted) return;
    setState(() {
      for (final user in users.children) {
        final data = user.value as Map;
        if (data['role'].toString() == '2') {
          farmers[user.key!] = '${data['name']}';
        }
      }
    });
  }

  void save() {
    if (name.text.trim().isEmpty || sn.text.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text('Please enter device name and serial number'),
        ),
      );
      return;
    }

    final data = {
      'name': name.text.trim(),
      'sn': sn.text.trim(),
      'status': online ? 'Online' : 'Offline',
      'farmerId': farmerId,
      'farmerName': farmers[farmerId] ?? 'Not assigned',
    };

    if (widget.device == null) {
      devicesRef.push().set(data); // Add
    } else {
      widget.device!.ref.update(data); // Update
    }
    Navigator.pop(context);
  }

  // Badha box no ek sarkho design
  InputDecoration boxStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: green),
      filled: true,
      fillColor: const Color(0xffF4F8F6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: green,
            child: Icon(Icons.sensors, color: Colors.white, size: 34),
          ),
          gap,
          Text(
            widget.device == null ? 'Add New Device' : 'Update Device',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          gap,
          TextField(
              controller: name,
              decoration: boxStyle('Device name', Icons.memory)),
          gap,
          TextField(
              controller: sn,
              decoration: boxStyle('Serial number', Icons.qr_code)),
          gap,
          DropdownButtonFormField<String>(
            // key badlay etle yaadi aavya pachhi box fari bane
            key: ValueKey(farmers.length),
            value: farmers.containsKey(farmerId) ? farmerId : '',
            isExpanded: true,
            decoration: boxStyle('Assign to farmer', Icons.person),
            items: [
              const DropdownMenuItem(value: '', child: Text('Not assigned')),
              for (final f in farmers.entries)
                DropdownMenuItem(value: f.key, child: Text(f.value)),
            ],
            onChanged: (value) => farmerId = value!,
          ),
          gap,
          SwitchListTile(
            title: Text(online ? 'Online' : 'Offline'),
            value: online,
            activeColor: green,
            onChanged: (value) => setState(() => online = value),
          ),
          gap,
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: save,
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('SAVE DEVICE'),
            ),
          ),
        ],
      ),
    );
  }
}
