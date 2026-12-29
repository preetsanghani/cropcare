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
      body: StreamBuilder<DatabaseEvent>(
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
                    title: Text('${(item.value as Map)[fields.first]}'),
                    subtitle: Text(fields
                        .skip(1)
                        .map((f) => '$f: ${(item.value as Map)[f] ?? '-'}')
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
  void openForm(BuildContext context, DataSnapshot? item) {
    final old = item == null ? {} : item.value as Map;
    final data = <String, Object?>{
      for (final f in fields) f: '${old[f] ?? ''}',
    };

    showDialog(
      context: context,
      builder: (box) => AlertDialog(
        title: Text(item == null ? 'Add' : 'Update'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final f in fields)
                TextFormField(
                  initialValue: '${data[f]}',
                  decoration: InputDecoration(labelText: f),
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
              if ('${data[fields.first]}'.isEmpty) return; // pehlu box jaruri
              item == null ? ref.push().set(data) : item.ref.update(data);
              Navigator.pop(box);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
