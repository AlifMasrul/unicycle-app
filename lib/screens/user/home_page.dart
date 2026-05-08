import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/common_widgets.dart';
import 'schedule_pickup_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2ECC71), Color(0xFF27AE60), Color(0xFF229954)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Fixed Header Section (NOT scrollable)
            _buildHeaderSection(authService),

            // Scrollable Recent Activity ONLY
            Expanded(
              child: _buildRecentActivitySection(authService),
            ),

            // Fixed Schedule Button (NOT scrollable)
            _buildScheduleButton(context),
          ],
        ),
      ),
    );
  }

  // ========== FIXED HEADER SECTION ==========
  
  Widget _buildHeaderSection(AuthService authService) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 1, 20, 12), // Reduced top from 20 to 8
      child: Column(
        children: [
          // Title
          const PageTitle(title: 'Home'),
          const SizedBox(height: 20), // Reduced from 20

          // Points Card + Conversion Rates
          _buildPointsAndRates(authService),
          const SizedBox(height: 16),

          // Recent Activity Title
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
                'Recent Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildPointsAndRates(AuthService authService) {
    return StreamBuilder<DocumentSnapshot>(
      stream: authService.getUserStream(),
      builder: (context, snapshot) {
        int points = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          points = data?['points'] ?? 0;
        }

        return WhiteCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Points Badge (Compact on Left)
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.stars, color: Colors.white, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        '$points',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'Cycle Points',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Conversion Rates (Compact on Right)
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Points per 500g',
                      style: TextStyle(
                        color: Color(0xFF95A5A6),
                        fontSize: 13, // Increased from 11
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildRateChip('Paper', '1 pt', Colors.orange),
                    const SizedBox(height: 6),
                    _buildRateChip('Plastic', '1 pt', Colors.red),
                    const SizedBox(height: 6),
                    _buildRateChip('Metal', '1 pt', Colors.grey),
                    const SizedBox(height: 6),
                    _buildRateChip('Electronic', '2 pts', Colors.blue),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRateChip(String label, String points, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            points,
            style: const TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ========== SCROLLABLE RECENT ACTIVITY SECTION ==========

  Widget _buildRecentActivitySection(AuthService authService) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .where('user_id', isEqualTo: authService.currentUser?.uid)
          .orderBy('booked_at', descending: true)
          .limit(8) // Only show 8 activities
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 2,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined, color: Colors.white, size: 48),
                    SizedBox(height: 12),
                    Text(
                      'No recent activity yet',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Schedule your first pickup!',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Show activities
        return ListView.builder(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
            return _buildActivityCard(data);
          },
        );
      },
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> data) {
    final status = data['status'] ?? 'pending';
    final date = formatDate(data['date']);
    final location = data['dropoff_point_name'] ?? 'Unknown';
    final points = data['points_earned'] ?? 0;
    
    // Get proper status color based on actual status
    Color statusColor;
    if (status == 'completed') {
      statusColor = const Color(0xFF2ECC71); // Green for completed
    } else if (status == 'accepted') {
      statusColor = const Color(0xFF3498DB); // Blue for accepted (in-progress)
    } else {
      statusColor = getStatusColor(status); // Orange for pending, Red for rejected
    }

    return WhiteCard(
      child: Row(
        children: [
          // Status Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getStatusIcon(status),
              color: statusColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location,
                  style: const TextStyle(
                    color: Color(0xFF2C3E50),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      date,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Status Badge or Points
          if (status == 'completed' && points > 0)
            PointsBadge(points: points)
          else
            StatusBadge(
              status: status == 'accepted' ? 'IN-PROGRESS' : status.toUpperCase(),
              color: statusColor,
            ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'accepted':
        return Icons.local_shipping;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  // ========== FIXED SCHEDULE BUTTON ==========

  Widget _buildScheduleButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SchedulePickupPage(),
                ),
              );
            },
            icon: const Icon(Icons.add_circle, size: 24),
            label: const Text(
              'Schedule Pickup',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}