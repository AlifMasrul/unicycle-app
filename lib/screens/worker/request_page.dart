import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/common_widgets.dart';

class RequestPage extends StatelessWidget {
  const RequestPage({super.key});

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
            const PageTitle(title: 'Pickup Requests'),
            const SizedBox(height: 20),
            Expanded(child: _buildRequestList(context)),
          ],
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========
  
  Widget _buildRequestList(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .where('status', isEqualTo: 'pending')
          .orderBy('booked_at', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(message: 'No pending requests');
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildRequestCard(context, doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildRequestCard(BuildContext context, String bookingId, Map<String, dynamic> data) {
    final userId = data['user_id'];
    final date = formatDate(data['date']);
    final time = formatTime(data['time']);
    final location = data['dropoff_point_name'] ?? 'Unknown Location';

    return WhiteCard(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with user info
          _buildUserHeader(userId),
          const SizedBox(height: 16),

          // Divider
          Container(height: 1, color: const Color(0xFFECF0F1)),
          const SizedBox(height: 16),

          // Info Grid
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoItem(
                      icon: Icons.calendar_today,
                      label: 'Date',
                      value: date,
                      color: const Color(0xFF3498DB),
                    ),
                    const SizedBox(height: 12),
                    InfoItem(
                      icon: Icons.access_time,
                      label: 'Time',
                      value: time,
                      color: const Color(0xFF9B59B6),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoItem(
                  icon: Icons.location_on,
                  label: 'Location',
                  value: '$location\nUNITEN',
                  color: const Color(0xFF2ECC71),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleRequest(context, bookingId, 'reject', data),
                  icon: const Icon(Icons.close, size: 20),
                  label: const Text(
                    'Decline',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFE74C3C),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xFFE74C3C), width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleRequest(context, bookingId, 'accept', data),
                  icon: const Icon(Icons.check, size: 20),
                  label: const Text(
                    'Accept',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserHeader(String userId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
      builder: (context, snapshot) {
        String userName = 'Loading...';
        if (snapshot.hasData && snapshot.data!.exists) {
          final userData = snapshot.data!.data() as Map<String, dynamic>?;
          userName = userData?['name'] ?? 'Unknown User';
        }

        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Requested by',
                    style: TextStyle(
                      color: Color(0xFF95A5A6),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Color(0xFF2C3E50),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const StatusBadge(
              status: 'PENDING',
              color: Color(0xFFF39C12),
            ),
          ],
        );
      },
    );
  }

  // ========== LOGIC ONLY ==========

  Future<void> _handleRequest(
    BuildContext context,
    String bookingId,
    String action,
    Map<String, dynamic> bookingData,
  ) async {
    // Format data for dialog
    final date = formatDate(bookingData['date']);
    final time = formatTime(bookingData['time']);
    final location = bookingData['dropoff_point_name'] ?? 'Unknown';

    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${action == 'accept' ? 'Accept' : 'Decline'} Request'),
        content: Text(
          'Are you sure you want to ${action} this pickup request?\n\n'
          'Date: $date\nTime: $time\nLocation: $location',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              action == 'accept' ? 'ACCEPT' : 'DECLINE',
              style: TextStyle(
                color: action == 'accept' ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Update Firestore
      await FirebaseFirestore.instance
          .collection('user_bookings')
          .doc(bookingId)
          .update({
        'status': action == 'accept' ? 'accepted' : 'rejected',
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Request ${action == 'accept' ? 'accepted' : 'declined'} successfully',
            ),
            backgroundColor: action == 'accept' ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}