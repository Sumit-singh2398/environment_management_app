// dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'eco_hub_page.dart';
import 'pickup_page.dart';
import 'leakage_report_page.dart';
import 'waste_calendar_page.dart';
import 'nearby_dustbin_page.dart';
import 'recycling_tips_page.dart';
import 'waste_storing_page.dart';
import 'rewards_page.dart';
import 'profile_page.dart';
import 'login_page.dart'; // 👈 logout के बाद redirect करने के लिए

class DashboardPage extends StatelessWidget {
  final List<_DashboardItem> items = [
    _DashboardItem("Request Pickup", Icons.local_shipping, PickupPage()),
    _DashboardItem("Leakage Report", Icons.report_problem, LeakageReportPage()),
    _DashboardItem("Waste Calendar", Icons.calendar_month, WasteCalendarPage()),
    _DashboardItem("Nearby Dustbins", Icons.delete, NearbyDustbinPage()),
    _DashboardItem("Recycling Tips", Icons.recycling, RecyclingTipsPage()),
    _DashboardItem("Waste Storing", Icons.inventory, WasteStoringPage()),
    _DashboardItem("Rewards", Icons.star, RewardsPage()),
    _DashboardItem("Eco Hub", Icons.lightbulb, EcoHubPage()),
  ];

  DashboardPage({super.key});

  // Change Password via email reset
  void _changePassword(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Password reset link sent to ${user.email}")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No email linked with this account.")),
      );
    }
  }

  // Logout → redirect to Login Page
  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "EcoSathi Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.green.shade400,
        centerTitle: true,
        elevation: 4,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),

      // 👇 Drawer
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                user?.displayName != null && user!.displayName!.isNotEmpty
                    ? user.displayName!
                    : (user?.email?.split('@')[0] ?? "User"),
              ),
              accountEmail: Text(user?.email ?? "No email"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.green),
              ),
              decoration: BoxDecoration(color: Colors.green),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text("User Profile"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfilePage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.lock),
              title: Text("Change Password"),
              onTap: () {
                Navigator.pop(context);
                _changePassword(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text("Logout"),
              onTap: () {
                Navigator.pop(context);
                _logout(context);
              },
            ),
          ],
        ),
      ),

      backgroundColor: Colors.green.shade100,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade100, Colors.green.shade300],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(18),
          child: GridView.builder(
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item.page),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade600, Colors.green.shade800],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Opacity(
                          opacity: 0.08,
                          child: Icon(Icons.eco, size: 80, color: Colors.white),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Opacity(
                          opacity: 0.05,
                          child: Icon(Icons.grass, size: 80, color: Colors.white),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.green.shade500,
                              radius: 30,
                              child: Icon(item.icon, size: 30, color: Colors.white),
                            ),
                            SizedBox(height: 12),
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardItem {
  final String title;
  final IconData icon;
  final Widget page;
  _DashboardItem(this.title, this.icon, this.page);
}
