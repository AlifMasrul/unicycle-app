import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/common_widgets.dart';
import 'pickup_confirmation_page.dart';

class StatusPage extends StatefulWidget {
  const StatusPage({super.key});

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  // ========== STATE VARIABLES ==========
  String _selectedFilter = 'All'; // All, Pending, In-Progress, Completed, Rejected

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
        child: Column(
          children: [
            const SizedBox(height: 20),
            const PageTitle(title: 'Pickup Status'),
            const SizedBox(height: 20),

            // Filter Tabs
            _buildFilterTabs(),
            const SizedBox(height: 16),

            // Status List
            Expanded(child: _buildStatusList()),
          ],
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========

  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: ['All', 'Pending', 'In-Progress', 'Completed', 'Rejected'].map((filter) {
          final isActive = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? Colors.white : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isActive ? const Color(0xFF3498DB) : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatusList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .orderBy('booked_at', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(message: 'No pickups yet');
        }

        // Filter by status
        final filteredDocs = _filterByStatus(snapshot.data!.docs);

        if (filteredDocs.isEmpty) {
          return EmptyState(
            message: 'No ${_selectedFilter.toLowerCase()} pickups',
            icon: Icons.filter_list_off,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final doc = filteredDocs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildStatusCard(context, doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildStatusCard(BuildContext context, String bookingId, Map<String, dynamic> data) {
    final status = data['status'] ?? 'pending';
    final date = formatDate(data['date']);
    final time = formatTime(data['time']);
    final location = data['dropoff_point_name'] ?? 'Unknown';
    final userId = data['user_id'];
    final statusColor = getStatusColor(status);

    // Show pickup button only for in-progress (accepted) status
    final showPickupButton = status.toLowerCase() == 'accepted';

    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              const IconContainer(
                icon: Icons.receipt_long,
                color: Color(0xFF3498DB),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: const TextStyle(
                        color: Color(0xFF2C3E50),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        color: Color(0xFF95A5A6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: _getStatusLabel(status), color: statusColor),
            ],
          ),
          const SizedBox(height: 12),

          // User Name
          _buildUserName(userId),
          const SizedBox(height: 8),

          // Location
          InfoRow(
            icon: Icons.location_on,
            text: location,
            color: const Color(0xFF2ECC71),
          ),

          // Pickup Button (only for in-progress)
          if (showPickupButton) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _navigateToPickupConfirmation(context, bookingId, data),
                icon: const Icon(Icons.check_circle, size: 20),
                label: const Text(
                  'Pickup',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserName(String? userId) {
    if (userId == null) {
      return const InfoRow(
        icon: Icons.person,
        text: 'Unknown User',
        color: Color(0xFF3498DB),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {
        String userName = 'Loading...';
        if (snapshot.hasData && snapshot.data!.exists) {
          final userData = snapshot.data!.data() as Map<String, dynamic>?;
          userName = userData?['name'] ?? 'Unknown User';
        }

        return InfoRow(
          icon: Icons.person,
          text: userName,
          color: const Color(0xFF3498DB),
        );
      },
    );
  }

  // ========== LOGIC ONLY ==========

  List<QueryDocumentSnapshot> _filterByStatus(List<QueryDocumentSnapshot> docs) {
    if (_selectedFilter == 'All') return docs;

    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final status = (data['status'] ?? 'pending').toString().toLowerCase();

      switch (_selectedFilter) {
        case 'Pending':
          return status == 'pending';
        case 'In-Progress':
          return status == 'accepted';
        case 'Completed':
          return status == 'completed';
        case 'Rejected':
          return status == 'rejected';
        default:
          return true;
      }
    }).toList();
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return 'IN-PROGRESS';
      case 'completed':
        return 'COMPLETED';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'PENDING';
    }
  }

  void _navigateToPickupConfirmation(
    BuildContext context,
    String bookingId,
    Map<String, dynamic> data,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PickupConfirmationPage(
          bookingId: bookingId,
          bookingData: data,
        ),
      ),
    );
  }
}