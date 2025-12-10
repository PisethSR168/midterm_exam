import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:midterm_exam/app_colors.dart';
//import 'package:midterm_exam/login_user.dart';
import 'package:midterm_exam/menu/about_us.dart';
import 'package:midterm_exam/menu/change_password.dart';
import 'package:midterm_exam/menu/contact_us.dart';
import 'package:midterm_exam/menu/faqs.dart';
import 'package:midterm_exam/menu/feed_back.dart';
import 'package:midterm_exam/menu/my_profile.dart';
import 'package:midterm_exam/menu/promotions.dart';
import 'package:midterm_exam/menu/terms_of_use.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key}); 

  
  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {

String? fullname;
    String? email;
    Future<void> _loadData() async {
      final sp = await SharedPreferences.getInstance();
      setState(() {
        fullname = sp.getString('FULLNAME');
        email = sp.getString('EMAIL');
      });
    }

    @override
    void initState() {
      super.initState();
      _loadData();
    }

    Future<void> logOut() async {
    // Implement logout functionality if needed    

    final sp = await SharedPreferences.getInstance();
    sp.clear();
    await FirebaseAuth.instance.signOut();

      
  }

  Future<void> confirmLogout(BuildContext context) async {
    // Implement confirm logout functionality if needed
    Navigator.of(context).pop(); // Close the drawer
    final isLogout = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text("Confirm Logout"),
            content: const Text("Are you sure you want to logout?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text("NO"),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text("YES"),
              ),
            ],
          );
        });
      if (isLogout == true) {
                
      logOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text('$fullname'),
            accountEmail: Text('$email'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.asset(
                  "assets/images/user.png",
                  fit: BoxFit.cover,
                  width: 60,
                  height: 60,
                ),
              ),
            ),
            decoration: BoxDecoration(color: AppColors.bgColor),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("About Us"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const AboutUs()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text("Contact Us"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ContactUs()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_offer),
            title: const Text("Promotions"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Promotions()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text("FAQs"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Faqs()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.feedback),
            title: const Text("Feedback"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FeedBack()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text("Terms of Use"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TermsOfUse()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text("My Profile"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyProfile()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text("Change Password"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChangePassword()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () => confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
