import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';


/// Stateful widget because form data changes
class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});


  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}


class _HelpSupportPageState extends State<HelpSupportPage> {
  /// GlobalKey is used to access Form state
  final _formKey = GlobalKey<FormState>();


  final dbRef = FirebaseDatabase.instance.ref("help_support");


  /// Controllers to read input values
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final messageController = TextEditingController();


  /// Dropdown selected value
  String? selectedIssue;


  bool isLoading = false;


  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    messageController.dispose();
    super.dispose();
  }


  /// Function called when SUBMIT button is pressed
  void submitForm() async {
    /// validate() checks all validators inside Form
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });


      try {
        await dbRef.push().set({
          "name": nameController.text.trim(),
          "email": emailController.text.trim(),
          "phone": phoneController.text.trim(),
          "issue": selectedIssue,
          "message": messageController.text.trim(),
          "status": "open",
        });


        if (!mounted) return;


        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Your message has been sent!"),
            backgroundColor: Colors.green,
          ),
        );


        /// Clear the form after success
        nameController.clear();
        emailController.clear();
        phoneController.clear();
        messageController.clear();
        setState(() {
          selectedIssue = null;
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error Occured!!!"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// App bar at top
      appBar: AppBar(
        title: const Text("Help & Support"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),


      /// Padding around page
      body: Padding(
        padding: const EdgeInsets.all(16),


        /// SingleChildScrollView avoids overflow on small screens
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ================= CONTACT INFO =================
              const Text(
                "Contact Us",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),


              const ListTile(
                leading: Icon(Icons.phone, color: Colors.green),
                title: Text("+91 9583282104 "),
                subtitle: Text("Call Support"),
              ),


              const ListTile(
                leading: Icon(Icons.email, color: Colors.green),
                title: Text("pritsanghani12@gmail.com"),
                subtitle: Text("Email Support"),
              ),


              const ListTile(
                leading: Icon(Icons.access_time, color: Colors.green),
                title: Text("Mon - Sun, 9:00 AM - 6:00 PM"),
                subtitle: Text("Support Hours"),
              ),


              const SizedBox(height: 20),


              /// ================= FAQ =================
              const Text(
                "Frequently Asked Questions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),


              const ExpansionTile(
                title: Text("How do I register a new account?"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      "Tap Register on the login screen, fill all details and tap REGISTER.",
                    ),
                  ),
                ],
              ),


              const ExpansionTile(
                title: Text("I forgot my password. What should I do?"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      "Tap Forgot Password on the login screen and enter your registered email or phone number.",
                    ),
                  ),
                ],
              ),


              const ExpansionTile(
                title: Text("How can I change my password?"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      "Go to Settings > Change Password, enter your current password and then the new password.",
                    ),
                  ),
                ],
              ),


              const ExpansionTile(
                title: Text("What does Device Offline mean?"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      "The sensor has stopped sending data. Check its power, battery and network connection.",
                    ),
                  ),
                ],
              ),


              const ExpansionTile(
                title: Text("Why am I not getting notifications?"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      "Allow notifications for CropCare in your phone settings and check your internet connection.",
                    ),
                  ),
                ],
              ),


              const SizedBox(height: 20),


              /// ================= SEND MESSAGE FORM =================
              const Text(
                "Send Us a Message",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),


              const SizedBox(height: 15),


              /// Form widget to group all input fields
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    /// ================= NAME FIELD =================
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Name",
                        border: OutlineInputBorder(),
                      ),


                      /// Validation logic
                      validator: (val) {
                        if (val!.isEmpty) {
                          return "Name is required";
                        } else if (val.length < 3) {
                          return "Minimum 3 characters required";
                        }
                        return null; // means valid
                      },
                    ),


                    const SizedBox(height: 15),


                    /// ================= EMAIL FIELD =================
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val!.isEmpty) {
                          return "Email is required";
                        } else if (!val.contains("@")) {
                          return "Enter valid Email";
                        }
                        return null;
                      },
                    ),


                    const SizedBox(height: 15),


                    /// ================= PHONE FIELD =================
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      decoration: const InputDecoration(
                        labelText: "Phone",
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val!.isEmpty) {
                          return "Phone number required";
                        } else if (val.length != 10) {
                          return "Phone must be 10 digits";
                        }
                        return null;
                      },
                    ),


                    const SizedBox(height: 15),


                    /// ================= ISSUE DROPDOWN =================
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Select Issue Type",
                        border: OutlineInputBorder(),
                      ),


                      /// Dropdown items
                      items: const [
                        DropdownMenuItem(
                          value: "Login Problem",
                          child: Text("Login Problem"),
                        ),
                        DropdownMenuItem(
                          value: "Device Problem",
                          child: Text("Device Problem"),
                        ),
                        DropdownMenuItem(
                          value: "Notification Problem",
                          child: Text("Notification Problem"),
                        ),
                        DropdownMenuItem(
                          value: "Other",
                          child: Text("Other"),
                        ),
                      ],


                      /// Store selected value
                      onChanged: (val) {
                        setState(() {
                          selectedIssue = val;
                        });
                      },


                      /// Validation for dropdown
                      validator: (val) {
                        if (val == null) {
                          return "Please select issue type";
                        }
                        return null;
                      },
                    ),


                    const SizedBox(height: 15),


                    /// ================= MESSAGE FIELD =================
                    TextFormField(
                      controller: messageController,
                      maxLines: 4, // multi-line input
                      decoration: const InputDecoration(
                        labelText: "Message",
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val!.isEmpty) {
                          return "Message is required";
                        } else if (val.length < 10) {
                          return "Minimum 10 characters required";
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),


              const SizedBox(height: 25),


              /// ================= SUBMIT BUTTON =================
              Center(
                child: ElevatedButton(
                  onPressed: isLoading ? null : submitForm,
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("SEND MESSAGE"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
