import 'package:firebase_database/firebase_database.dart';

// Koi pan kaam thay tyare eni nondh 'activities' ma save karo
// tab: card dabavta kayu tab kholvu (0 = kai nahi, 1 = Farmers, 2 = Devices)
void logActivity(String title, String detail, {int tab = 0}) {
  FirebaseDatabase.instance.ref('activities').push().set({
    'title': title,
    'detail': detail,
    'tab': tab,
    'time': ServerValue.timestamp,
  });
}