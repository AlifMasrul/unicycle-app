import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/unicycle_header.dart';
import '../../widgets/admin_bottom_nav.dart';
import 'manage_rewards_page.dart';
import 'admin_profile_page.dart';
import 'manage_users_page.dart';
import 'companies_page.dart';
import 'admin_dashboard_widgets.dart';

// ============================================================================
// ADMIN DASHBOARD - Main container with bottom navigation
// ============================================================================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AdminHomePage(),
    const ManageUsersPage(),
    const CompaniesPage(),
    const ManageRewardsPage(),
    const AdminProfilePage(),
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
      bottomNavigationBar: AdminBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

// ============================================================================
// ADMIN HOME PAGE - Dashboard logic (first tab)
// ============================================================================
class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667EEA),
            Color(0xFF764BA2),
            Color(0xFF667EEA),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: FutureBuilder<Map<String, dynamic>?>(
          future: authService.getUserData(),
          builder: (context, snapshot) {
            final adminName = snapshot.data?['name'] ?? 'Admin';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // Welcome Card
                  WelcomeCard(adminName: adminName),
                  const SizedBox(height: 24),

                  // Stats Row
                  _buildStatsSection(),
                  const SizedBox(height: 24),

                  // Total Recycle Weight Card
                  _buildRecycleWeightSection(),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ========== STATS SECTION ==========

  Widget _buildStatsSection() {
    return Column(
      children: [
        // Total Users
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'user')
              .snapshots(),
          builder: (context, snapshot) {
            final count = snapshot.data?.docs.length ?? 0;
            return StatsCard(
              icon: Icons.people,
              label: 'Total Users',
              value: count.toString(),
              color: const Color(0xFF3498DB),
            );
          },
        ),
        const SizedBox(height: 16),

        // Total Workers
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'worker')
              .snapshots(),
          builder: (context, snapshot) {
            final count = snapshot.data?.docs.length ?? 0;
            return StatsCard(
              icon: Icons.work,
              label: 'Total Workers',
              value: count.toString(),
              color: const Color(0xFF9B59B6),
            );
          },
        ),
        const SizedBox(height: 16),

        // Total Pickups
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('user_bookings')
              .where('status', isEqualTo: 'completed')
              .snapshots(),
          builder: (context, snapshot) {
            final count = snapshot.data?.docs.length ?? 0;
            return StatsCard(
              icon: Icons.recycling,
              label: 'Completed Pickups',
              value: count.toString(),
              color: const Color(0xFF2ECC71),
            );
          },
        ),
      ],
    );
  }

  // ========== RECYCLE WEIGHT SECTION ==========

  Widget _buildRecycleWeightSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .where('status', isEqualTo: 'completed')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const DashboardLoadingState();
        }

        double totalWeight = 0.0;
        Map<String, double> breakdown = {
          'Plastic': 0.0,
          'Paper': 0.0,
          'Metal': 0.0,
          'Electronic': 0.0,
        };

        for (var doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;

          // Calculate from individual weight fields
          final plasticWeight = _toDouble(data['plastic_weight']);
          final paperWeight = _toDouble(data['paper_weight']);
          final metalWeight = _toDouble(data['metal_weight']);
          final electronicWeight = _toDouble(data['electronic_weight']);

          breakdown['Plastic'] = (breakdown['Plastic'] ?? 0.0) + plasticWeight;
          breakdown['Paper'] = (breakdown['Paper'] ?? 0.0) + paperWeight;
          breakdown['Metal'] = (breakdown['Metal'] ?? 0.0) + metalWeight;
          breakdown['Electronic'] = (breakdown['Electronic'] ?? 0.0) + electronicWeight;

          totalWeight += plasticWeight + paperWeight + metalWeight + electronicWeight;
        }

        // Remove zero values
        breakdown.removeWhere((key, value) => value == 0.0);

        return RecycleWeightCard(
          totalWeight: totalWeight,
          breakdown: breakdown,
        );
      },
    );
  }

  // ========== HELPER ==========

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}