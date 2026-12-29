
import 'package:flutter/material.dart';

class farmers extends StatelessWidget{
  const farmers({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 150,
        backgroundColor: Colors.green,
        elevation: 0,
        scrolledUnderElevation: 0,

        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xffF147917),
              Color(0xffF33A036),
                Color(0xffF52C755),],

              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        title: Row(
          children: [
            Container(
              height: 45,
              width: 45,
              padding: const EdgeInsets.all(5),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(1.0),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),

              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/cropcarelogo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(width: 8),

            const Text(
              "CropCare",
              style: TextStyle(
                color: Colors.black,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_outlined,
              color: Colors.black,
              size: 29,
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.person_outline,
              color: Colors.black,
              size: 29,
            ),
          ),

          const SizedBox(width: 5),


        ],
      ),

      // =====================================================
      // DRAWER
      // =====================================================

      drawer: Drawer(
        backgroundColor: Color(0xff56CD59),
        width: 320,

        child: SafeArea(
          child:SingleChildScrollView(
          child: Column(
            children: [

              // PROFILE HEADER
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),

                decoration: BoxDecoration(
                  image: DecorationImage(
                     // fit: BoxFit.cover,
                    image: NetworkImage(
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_lWyTwmv0ydNFsEN1EwsbyJ1j1ghEvmfDCMjRnDfrEA&s=10",
                    ),
                  ),

                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),

                child: Column(
                  children: [

                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,

                      child: Icon(
                        Icons.person,
                        size: 70,
                        color: Colors.green,
                      ),
                    ),

                    SizedBox(height: 10),

                    Text(
                      "Admin",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 5),

                    Text(
                      "admin@cropcare.com",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    SizedBox(height: 8),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          Icon(
                            Icons.circle,
                            size: 10,
                            color: Colors.green,
                          ),

                          SizedBox(width: 5),

                          Text(
                            "Online",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 15),


              drawerItem(
                icon: Icons.dashboard_outlined,
                title: "Dashboard",
                onTap: () {},
              ),

              drawerItem(
                icon: Icons.agriculture,
                title: "My Farms",
                onTap: () {},
              ),

              drawerItem(
                icon: Icons.eco_outlined,
                title: "Crop Health & Tips",
                onTap: () {},
              ),

              drawerItem(
                icon: Icons.water_drop_outlined,
                title: "Soil Moisture",
                onTap: () {},
              ),

              drawerItem(
                icon: Icons.water_outlined,
                title: "Water Leval",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.water_damage_outlined,
                title: "Irrigation Control",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.security_outlined,
                title: "Security Monitoring",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.notifications_active_outlined,
                title: "Alerts & Notification",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.chat_outlined,
                title: "Inquiry & Saggestions",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.report_problem_outlined,
                title: "Complaints",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.rate_review_outlined,
                title: "Reviews & Feedback",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.analytics_outlined,
                title: "Activity Reports",
                onTap: () {},
              ),
              drawerItem(
                icon: Icons.settings_outlined,
                title: "Setting",
                onTap: () {},
              ),


              Padding(
                padding: EdgeInsets.all(15),

                child: SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                        context,
                        '/login',
                      );
                    },

                    icon: Icon(Icons.logout),

                    label: Text(
                      "Logout",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red,
                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),)
       // body: ,
    );
  }
}

Widget drawerItem({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
}) {
  return ListTile(

    leading: Icon(
      icon,
      color: Colors.white,
    ),

    title: Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
    ),

    trailing: Icon(
      Icons.arrow_forward_ios,
      size: 15,
      color: Colors.white,
    ),

    onTap: onTap,
  );
}

