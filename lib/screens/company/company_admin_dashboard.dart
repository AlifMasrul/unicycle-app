import 'package:flutter/material.dart';
import '../../widgets/unicycle_header.dart';
import '../../widgets/company_admin_bottom_nav.dart';
import '../worker/worker_home_page.dart';
import '../admin/companies_page.dart';
import '../worker/status_page.dart';
import '../worker/worker_profile_page.dart';

class CompanyAdminDashboard extends StatefulWidget {
  const CompanyAdminDashboard({super.key});

  @override
  State<CompanyAdminDashboard> createState() => _CompanyAdminDashboardState();
}

class _CompanyAdminDashboardState extends State<CompanyAdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const WorkerHomePage(), // Company stats
    const CompaniesPage(), // Manage companies
    const StatusPage(), // Recycling history/status
    const WorkerProfilePage(), // Company admin profile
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
      bottomNavigationBar: CompanyAdminBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}