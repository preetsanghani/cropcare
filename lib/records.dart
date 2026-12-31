import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

// Ek j page: Inquiry, Feedback, Crop Tips, Farm ane Crop Records badha mate
class RecordPage extends StatelessWidget {
  final String title; // upar dekhatu naam
  final String node; // Firebase ma kya save karvu
  final List<String> fields; // form na box

  const RecordPage({
    super.key,
    required this.title,
    required this.node,
    required this.fields,
  });

  // DD pramane size
  static const sizes = {
    'farm_name': 50, 'location': 255, 'title': 50, 'description': 255,
    'category': 10, 'image': 255, 'subject': 255, 'message': 255,
    'reply': 255, 'review': 255,
  };

  bool isUser(String f) => f == 'u_id' || f == 'user_id';

  // Farmer id : naam
  Future<Map<String, String>> loadFarmers() async {
    final snap = await FirebaseDatabase.instance.ref('registeration').get();
    return {
      for (final u in snap.children)
        if ('${(u.value as Map)['role']}' == '2')
          u.key!: '${(u.value as Map)['name']}',
    };
  }

  DatabaseReference get ref => FirebaseDatabase.instance.ref(node);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xff075E2F),
        foregroundColor: Colors.white,
      ),
      // + button = navi entry
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(context, null),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<Map<String, String>>(
        future: loadFarmers(),
        builder: (context, users) => StreamBuilder<DatabaseEvent>(
          stream: ref.onValue, // READ
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snapshot.data!.snapshot.children.toList();
            if (list.isEmpty) return const Center(child: Text('No data'));

            return ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              children: [
                for (final item in list)
                  Card(
                    child: ListTile(
                      title: Text('${(item.value as Map)[fields.first] ?? '-'}'),
                      subtitle: Text(fields
                          .skip(1)
                          .map((f) {
                        final v = (item.value as Map)[f] ?? '-';
                        final name = users.data?[v] ?? v;
                        return '$f: ${isUser(f) ? name : v}';
                      })
                          .join('\n')),
                      onTap: () => openForm(context, item), // EDIT / REPLY
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => confirmDelete(context, item), // DELETE
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void confirmDelete(BuildContext context, DataSnapshot item) {
    showDialog(
      context: context,
      builder: (box) => AlertDialog(
        title: const Text('Delete?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(box), child: const Text('No')),
          TextButton(
              onPressed: () {
                item.ref.remove();
                Navigator.pop(box);
              },
              child: const Text('Yes')),
        ],
      ),
    );
  }

  // item null hoy to ADD, nahi to UPDATE
  Future<void> openForm(BuildContext context, DataSnapshot? item) async {
    final old = item == null ? {} : item.value as Map;
    final data = <String, Object?>{
      for (final f in fields) f: '${old[f] ?? (f == 'status' ? '1' : '')}',
    };
    final farmers =
    fields.any(isUser) ? await loadFarmers() : <String, String>{};
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (box) => AlertDialog(
        title: Text(item == null ? 'Add' : 'Update'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final f in fields)
                if (isUser(f))
                  DropdownButtonFormField<String>(
                    value: farmers.containsKey(data[f]) ? '${data[f]}' : null,
                    decoration: const InputDecoration(labelText: 'Farmer'),
                    items: [
                      for (final u in farmers.entries)
                        DropdownMenuItem(value: u.key, child: Text(u.value)),
                    ],
                    onChanged: (value) => data[f] = value ?? '',
                  )
                else
                  TextFormField(
                    initialValue: '${data[f]}',
                    maxLength: sizes[f],
                    decoration: InputDecoration(
                        labelText:
                        f == 'status' ? 'status (1 active, 0 inactive)' : f),
                    onChanged: (value) => data[f] = value.trim(),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(box), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              String? error;
              for (final f in fields) {
                final v = '${data[f]}';
                if (v.isEmpty && f != 'reply' && f != 'image') {
                  error = '$f is required';
                } else if (f == 'area' && double.tryParse(v) == null) {
                  error = 'area must be a number';
                } else if (f == 'rating' &&
                    !RegExp(r'^[1-5]$').hasMatch(v)) {
                  error = 'rating must be 1 to 5';
                } else if (f == 'status' && v != '0' && v != '1') {
                  error = 'status must be 0 or 1';
                }
              }
              if (error != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error)));
                return;
              }
              final save = {...data};
              if (fields.contains('area')) {
                save['area'] = double.parse('${data['area']}');
              }
              // inquiry: 0 pending, 1 resolved
              if (fields.contains('reply')) {
                save['status'] = '${data['reply']}'.isEmpty ? '0' : '1';
              }
              if (item == null) {
                ref.push().set({...save, 'timestamp': DateTime.now().toIso8601String()});
              } else {
                item.ref.update(save);
              }
              Navigator.pop(box);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
