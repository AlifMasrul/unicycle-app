import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/common_widgets.dart';

class WorkerHomePage extends StatelessWidget {
  const WorkerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3498DB), Color(0xFF2980B9), Color(0xFF1F618D)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildStats(),
              const SizedBox(height: 16),
              _buildTotalPickups(),
              const SizedBox(height: 24),
              _buildRecentSection(),
            ],
          ),
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.dashboard_rounded, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 12),
        const PageTitle(title: 'Company Dashboard'),
      ],
    );
  }

  // Stats Cards
  Widget _buildStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('user_bookings').snapshots(),
      builder: (context, snapshot) {
        final stats = _calculateStats(snapshot.data?.docs ?? []);
        
        return Row(
          children: [
            StatsCard(
              title: 'Pending Pickups',
              count: stats['pending']!,
              icon: Icons.pending_actions,
              badge: 'PENDING',
              gradientColors: const [Color(0xFFF39C12), Color(0xFFE67E22)],
            ),
            const SizedBox(width: 16),
            StatsCard(
              title: 'Complete Pickups',
              count: stats['completed']!,
              icon: Icons.check_circle,
              badge: 'DONE',
              gradientColors: const [Color(0xFF2ECC71), Color(0xFF27AE60)],
            ),
          ],
        );
      },
    );
  }

  // Total Pickups
  Widget _buildTotalPickups() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('user_bookings').snapshots(),
      builder: (context, snapshot) {
        final total = snapshot.data?.docs.length ?? 0;
        
        return WhiteCard(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Pickups',
                      style: TextStyle(color: Color(0xFF7F8C8D), fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '$total',
                      style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 32, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF3498DB).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'ALL TIME',
                  style: TextStyle(color: Color(0xFF3498DB), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Recent Pickups Section
  Widget _buildRecentSection() {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.history, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Text(
              'Recent Recycle Pickups',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildRecentList(),
      ],
    );
  }

  // Recent Pickups List
  Widget _buildRecentList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .orderBy('booked_at', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(message: 'No pickups yet');
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return _buildPickupCard(data);
          }).toList(),
        );
      },
    );
  }

  // Pickup Card
  Widget _buildPickupCard(Map<String, dynamic> data) {
    final location = data['dropoff_point_name'] ?? 'Unknown';
    final status = data['status'] ?? 'pending';
    final weight = data['total_weight'] ?? 'N/A';
    final points = data['points_earned'] ?? 0;
    
    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconContainer(icon: Icons.location_on, color: Color(0xFF3498DB)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location,
                      style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const Text('UNITEN', style: TextStyle(color: Color(0xFF95A5A6), fontSize: 11)),
                  ],
                ),
              ),
              StatusBadge(status: status, color: getStatusColor(status)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildChip(Icons.calendar_today, formatDate(data['date'])),
              if (weight != 'N/A') _buildChip(Icons.scale, weight),
              if (points > 0) _buildChip(Icons.stars, '$points pts', const Color(0xFFF39C12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChip(IconData icon, String text, [Color? color]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? const Color(0xFF3498DB)).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color ?? const Color(0xFF3498DB)),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color ?? const Color(0xFF3498DB), fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ========== LOGIC ONLY ==========
  
  Map<String, int> _calculateStats(List<QueryDocumentSnapshot> docs) {
    int pending = 0;
    int completed = 0;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'];
      if (status == 'pending') pending++;
      if (status == 'completed') completed++;
    }

    return {'pending': pending, 'completed': completed};
  }
}