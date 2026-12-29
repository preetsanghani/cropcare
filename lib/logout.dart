import 'package:cropcare/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Logout extends StatelessWidget{
  const Logout({super.key});

  void logout(BuildContext context) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: (){logout(context);}, child: Text("Logout"));

  }

}