import 'package:flutter/material.dart';
import '../../widgets/unicycle_header.dart';
import '../../widgets/worker_bottom_nav.dart';
import 'worker_home_page.dart';
import 'request_page.dart';
import 'history_page.dart';
import 'status_page.dart';
import 'worker_profile_page.dart';

class WorkerDashboard extends StatefulWidget {
  const WorkerDashboard({super.key});

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const WorkerHomePage(),
    const RequestPage(),
    const HistoryPage(),
    const StatusPage(),
    const WorkerProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: const UniCycleHeader(),
          ),
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar: WorkerBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

