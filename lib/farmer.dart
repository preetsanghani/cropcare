import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'addfarmer.dart';

class FarmerRecords extends StatefulWidget {
  const FarmerRecords({super.key});

  @override
  State<FarmerRecords> createState() => _FarmerRecordsState();
}

class _FarmerRecordsState extends State<FarmerRecords> {
  int selectedTab = 0;

  TextEditingController searchController = TextEditingController();

  // Filled from Firebase (registered farmers only)
  List<Map<String, dynamic>> farmers = [];
  bool isLoading = true;
  String? error;
  StreamSubscription<DatabaseEvent>? subscription;

  @override
  void initState() {
    super.initState();
    // onValue runs again every time a new farmer registers
    subscription = FirebaseDatabase.instance.ref('registeration').onValue.listen(
          (event) {
        final data = event.snapshot.value;
        final loaded = <Map<String, dynamic>>[];

        if (data is Map) {
          data.forEach((key, value) {
            // role '2' = farmer
            if (value is Map && value['role'].toString() == '2') {
              loaded.add({
                'id': key.toString(),
                'name': (value['name'] ?? '').toString(),
                'phone': (value['phone'] ?? '').toString(),
                'email': (value['email'] ?? '').toString(),
                'address': (value['address'] ?? '').toString(),
                'active': value['status'].toString() == '1',
              });
            }
          });
        }

        setState(() {
          farmers = loaded;
          isLoading = false;
          error = null;
        });
      },
      onError: (e) {
        setState(() {
          isLoading = false;
          error = 'Could not load farmers: $e';
        });
      },
    );
  }

  @override
  void dispose() {
    subscription?.cancel();
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredFarmers {
    String search = searchController.text.toLowerCase();

    return farmers.where((farmer) {
      bool isActive = farmer['active'] == true;

      bool matchesTab = selectedTab == 0 ||
          (selectedTab == 1 && isActive) ||
          (selectedTab == 2 && !isActive);

      bool matchesSearch =
          farmer['name'].toString().toLowerCase().contains(search) ||
              farmer['phone'].toString().contains(search) ||
              farmer['address'].toString().toLowerCase().contains(search);

      return matchesTab && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    int allCount = farmers.length;
    int activeCount = farmers.where((f) => f['active'] == true).length;
    int inactiveCount = allCount - activeCount;

    final list = filteredFarmers;

    return Scaffold(
      backgroundColor: const Color(0xffF5F8FA),

      body: Column(
        children: [
          // Title + Add Farmer button
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Farmer Records',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddFarmerPage()),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Farmer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff087D50),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search farmers by name, phone or location...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Tabs
          Row(
            children: [
              tabButton('All ($allCount)', 0),
              tabButton('Active ($activeCount)', 1),
              tabButton('Inactive ($inactiveCount)', 2),
            ],
          ),

          // Farmer List
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                ? Center(child: Text(error!))
                : list.isEmpty
                ? const Center(child: Text('No farmers found'))
                : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: list.length,
              itemBuilder: (context, index) {
                var farmer = list[index];
                bool isActive = farmer['active'] == true;

                return Card(
                  color: Colors.white,
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Profile Icon
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.green.shade100,
                          child: Text(
                            farmer['name'].toString().isEmpty
                                ? '?'
                                : farmer['name'].toString()[0].toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xff087D50),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Farmer Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      farmer['name'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? Colors.green.shade100
                                          : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Text(
                                      isActive ? 'Active' : 'Inactive',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isActive
                                            ? Colors.green
                                            : Colors.grey.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              detailRow(Icons.phone, farmer['phone']),
                              detailRow(Icons.email, farmer['email']),
                              detailRow(Icons.location_on, farmer['address']),
                            ],
                          ),
                        ),

                        // More Options
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'view') viewFarmer(farmer);
                            if (value == 'edit') editFarmer(farmer);
                            if (value == 'status') {
                              updateFarmer(farmer['id'],
                                  {'status': isActive ? '0' : '1'});
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                                value: 'view', child: Text('View Details')),
                            const PopupMenuItem(
                                value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'status',
                              child: Text(
                                  isActive ? 'Make Inactive' : 'Make Active'),
                            ),
                          ],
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

  Future<void> updateFarmer(String id, Map<String, Object?> data) async {
    try {
      await FirebaseDatabase.instance
          .ref('registeration')
          .child(id)
          .update(data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }

  void viewFarmer(Map<String, dynamic> farmer) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(farmer['name']),
        content: Text(
          'Phone: ${farmer['phone']}\n\n'
              'Email: ${farmer['email']}\n\n'
              'Address: ${farmer['address']}\n\n'
              'Status: ${farmer['active'] ? 'Active' : 'Inactive'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void editFarmer(Map<String, dynamic> farmer) {
    final formKey = GlobalKey<FormState>();
    String name = farmer['name'];
    String phone = farmer['phone'];
    String address = farmer['address'];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Farmer'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  maxLength: 50,
                  decoration: const InputDecoration(labelText: 'Name'),
                  onChanged: (v) => name = v.trim(),
                  validator: (v) =>
                  v!.trim().isEmpty ? 'Please enter name' : null,
                ),
                TextFormField(
                  initialValue: phone,
                  maxLength: 10,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  onChanged: (v) => phone = v.trim(),
                  validator: (v) =>
                  RegExp(r'^[6-9][0-9]{9}$').hasMatch(v!.trim())
                      ? null
                      : 'Enter a valid 10 digit number',
                ),
                TextFormField(
                  initialValue: address,
                  maxLength: 255,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Address'),
                  onChanged: (v) => address = v.trim(),
                  validator: (v) =>
                  v!.trim().isEmpty ? 'Please enter address' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext);
              updateFarmer(farmer['id'], {
                'name': name,
                'phone': int.parse(phone),
                'address': address,
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Tab Button
  Widget tabButton(String title, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selectedTab == index
                ? const Color(0xff087D50)
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: selectedTab == index ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Farmer Detail Row
  Widget detailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 13, color: Colors.blueGrey),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.blueGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}