import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'activity_log.dart';

// Admin ahiya badhi complaint jove, reply aape ane Resolve kare
class ComplaintsPage extends StatelessWidget {
  const ComplaintsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Help & Support form no data aa jagya e save thay che
    final ref = FirebaseDatabase.instance.ref('help_support');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaints'),
        backgroundColor: const Color(0xff075E2F),
        foregroundColor: Colors.white,
      ),

      // StreamBuilder: Firebase ma data badlay etle screen jate update thay
      body: StreamBuilder<DatabaseEvent>(
        stream: ref.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Badhi complaint ni list
          final list = snapshot.data!.snapshot.children.toList();

          if (list.isEmpty) {
            return const Center(child: Text('No complaints'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              final data = item.value as Map; // ek complaint no data
              final resolved = data['status'] == '1';

              return Card(
                child: ListTile(
                  title: FutureBuilder<DataSnapshot>(
                    future: FirebaseDatabase.instance
                        .ref('registeration/${data['user_id'] ?? 'none'}')
                        .get(),
                    builder: (context, snap) {
                      final user = snap.data?.value;
                      return Text(user is Map
                          ? '${user['name']} - ${user['phone']}'
                          : 'Unknown user');
                    },
                  ),
                  subtitle: Text(
                    '${data['message']}\n'
                        'Reply: ${data['admin_response'] ?? 'Not replied'}',
                  ),
                  trailing: Text(
                    resolved ? 'Resolved' : 'Open',
                    style: TextStyle(
                      color: resolved ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Card par click karta reply box khule
                  onTap: () => showReply(context, item.ref, data),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Reply lakhva mate no popup
  void showReply(BuildContext context, DatabaseReference itemRef, Map data) {
    String reply = (data['admin_response'] ?? '').toString();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reply to complaint'),
        content: TextFormField(
          maxLength: 255,
          initialValue: reply,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Write your reply'),
          onChanged: (value) => reply = value.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reply.isEmpty) return; // khali reply save na thay

              // update: khali aa be field badlay, baki data tem j rahe
              itemRef.update({'admin_response': reply, 'status': '1'});
              logActivity('Complaint resolved', '${data['message']}');
              Navigator.pop(dialogContext);
            },
            child: const Text('Send & Resolve'),
          ),
        ],
      ),
    );
  }
}
