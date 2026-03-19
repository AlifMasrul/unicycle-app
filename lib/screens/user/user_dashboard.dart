import 'package:flutter/material.dart';
import '../../widgets/unicycle_header.dart';
import '../../widgets/unicycle_bottom_nav.dart';
import 'home_page.dart';
import 'rewards_page.dart';
import 'activity_page.dart';
import 'profile_page.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const RewardsPage(),
    const ActivityPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header with SafeArea
          const SafeArea(
            bottom: false,
            child: UniCycleHeader(),
          ),
          // Page content
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar: UniCycleBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}