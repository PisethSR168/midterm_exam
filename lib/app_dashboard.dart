import 'package:flutter/material.dart';
import 'package:midterm_exam/app_colors.dart';
import 'package:midterm_exam/card/categories.dart';
import 'package:midterm_exam/card/contacts.dart';
import 'package:midterm_exam/card/group.dart';
import 'package:midterm_exam/card/help.dart';
import 'package:midterm_exam/card/my_order.dart';
import 'package:midterm_exam/card/products.dart';
import 'package:midterm_exam/card/setting.dart';
import 'package:midterm_exam/card/top_news.dart';
import 'package:midterm_exam/navigation_menu.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppDashboard extends StatefulWidget {
  const AppDashboard({super.key});

  @override
  State<AppDashboard> createState() => _AppDashboardState();
}

class _AppDashboardState extends State<AppDashboard> {
  String? fullname;
  Future<void> _loadData() async {
    final sp = await SharedPreferences.getInstance();
    setState(() {
      fullname = sp.getString('FULLNAME');
    });
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String msggreeting() {
    DateTime timeNow = DateTime.now();
    int hours = timeNow.hour;
    var msg = "";
    if (hours >= 1 && hours < 12) {
      msg = "Good Morning!";
    } else if (hours >= 12 && hours < 16) {
      msg = "Good Afternoon!";
    } else {
      msg = "Good Evening!";
    }
    return msg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Piseth"),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                child: ListTile(
                  leading: Icon(
                    Icons.add_shopping_cart,
                    color: AppColors.bgColor,
                  ),
                  title: Text('New Order'),
                ),
              ),
              const PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.share, color: AppColors.bgColor),
                  title: Text('Popular Items'),
                ),
              ),
              const PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.favorite, color: AppColors.bgColor),
                  title: Text('Favorite Items'),
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: const NavigationMenu(), // Replaced with NavigationMenu widget
      body: Container(
        color: AppColors.bgHome,
        child: Stack(
          children: <Widget>[
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
            ),
            ListView(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  height: 140,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Stack(
                      children: <Widget>[
                        Container(
                          margin: EdgeInsets.all(10),
                          child: Text(
                            msggreeting(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.bgColor,
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.fromLTRB(10, 36, 10, 10),
                          child: Text(
                            "$fullname",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 218, 113, 248),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Row(
                            children: <Widget>[
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.bgColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const MyOrder(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "My Orders".toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const TopNews(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "Top News".toUpperCase(),
                                  style: TextStyle(color: AppColors.bgColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          bottom: 10,
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.bgColor,
                            child: Padding(
                              padding: const EdgeInsets.all(3.0),
                              child: ClipOval(
                                child: Image.asset(
                                  "assets/images/user.png",
                                  fit: BoxFit.cover,
                                  width: 80,
                                  height: 80,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  children: <Widget>[
                    _buildGridCard(
                      "Contact",
                      Icons.contact_page,
                      Contacts(),
                    ),
                    _buildGridCard("Group", Icons.group, const Group()),
                    _buildGridCard(
                      "Product",
                      Icons.production_quantity_limits,
                      const Products(),
                    ),
                    _buildGridCard(
                      "Category",
                      Icons.category,
                      const Categories(),
                    ),
                    _buildGridCard("Help", Icons.help, const Help()),
                    _buildGridCard("Setting", Icons.settings, const Setting()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(String title, IconData icon, Widget destination) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: const BorderRadius.all(Radius.circular(180)),
              ),
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.all(10),
              child: Icon(icon, size: 80, color: AppColors.white),
            ),
            const SizedBox(height: 15),
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.bgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
