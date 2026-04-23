import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RequestPage extends StatelessWidget {
  const RequestPage({super.key});

  Future<void> _handleRequest(
    BuildContext context,
    String bookingId,
    String action,
    Map<String, dynamic> bookingData,
  ) async {
    // Format date and time for display
    final dateValue = bookingData['date'];
    final timeValue = bookingData['time'];
    final location = bookingData['dropoff_point_name'] ?? 'Unknown';
    
    String userDate = 'Unknown';
    String userTime = 'Unknown';
    
    // Handle date formatting
    if (dateValue != null) {
      if (dateValue is Timestamp) {
        final dateTime = dateValue.toDate();
        userDate = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      } else {
        userDate = dateValue.toString();
      }
    }
    
    // Handle time formatting
    if (timeValue != null) {
      if (timeValue is Timestamp) {
        final dateTime = timeValue.toDate();
        final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
        final period = dateTime.hour >= 12 ? 'PM' : 'AM';
        userTime = '${hour}:${dateTime.minute.toString().padLeft(2, '0')} $period';
      } else {
        userTime = timeValue.toString();
      }
    }

    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${action == 'accept' ? 'Accept' : 'Decline'} Request'),
        content: Text(
          'Are you sure you want to ${action} this pickup request?\n\n'
          'Date: $userDate\n'
          'Time: $userTime\n'
          'Location: $location',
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
      // Update booking status
      await FirebaseFirestore.instance
          .collection('user_bookings')
          .doc(bookingId)
          .update({
        'status': action == 'accept' ? 'accepted' : 'rejected',
        '${action}ed_at': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              action == 'accept'
                  ? '✅ Pickup request accepted!'
                  : '❌ Pickup request declined',
            ),
            backgroundColor: action == 'accept' ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A5C3A),
            Color(0xFF12A862),
            Color(0xFF15C76E),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Title
            const Text(
              'Pickup Request',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            const Text(
              'Recent Recycle Pickups',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            // Pickup Requests List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('user_bookings')
                    .where('status', isEqualTo: 'pending')
                    .orderBy('booked_at', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No pending pickup requests',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  final requests = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final doc = requests[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final bookingId = doc.id;
                      
                      // Safely convert date and time to readable strings
                      final dateValue = data['date'];
                      final timeValue = data['time'];
                      
                      String date = 'N/A';
                      String time = 'N/A';
                      
                      // Handle date - could be Timestamp or String
                      if (dateValue != null) {
                        if (dateValue is Timestamp) {
                          // Convert Timestamp to readable date
                          final dateTime = dateValue.toDate();
                          date = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
                        } else {
                          // Already a string (e.g., "14/1/2025")
                          date = dateValue.toString();
                        }
                      }
                      
                      // Handle time - could be Timestamp or String
                      if (timeValue != null) {
                        if (timeValue is Timestamp) {
                          final dateTime = timeValue.toDate();
                          final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
                          final period = dateTime.hour >= 12 ? 'PM' : 'AM';
                          time = '${hour}:${dateTime.minute.toString().padLeft(2, '0')} $period';
                        } else {
                          // Already a string (e.g., "14:00 PM")
                          time = timeValue.toString();
                        }
                      }
                      
                      final location = data['dropoff_point_name']?.toString() ?? 'Unknown Location';
                      final userId = data['user_id'];

                      // Fetch user name from users collection
                      return StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(userId)
                            .snapshots(),
                        builder: (context, userSnapshot) {
                          String userName = 'Loading...';
                          
                          if (userSnapshot.hasData && userSnapshot.data!.exists) {
                            final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
                            userName = userData?['name'] ?? 'Unknown User';
                          }

                          return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D6B42),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date and Time Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Date and Time
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // User Name
                                      const Text(
                                        'User:',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        userName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      
                                      const Text(
                                        'Date:',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        date,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Time:',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        time,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Location and Status
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Location:',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        location,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Status:',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'Pending',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Accept and Decline Buttons
                            Row(
                              children: [
                                // Accept Button
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _handleRequest(
                                      context,
                                      bookingId,
                                      'accept',
                                      data,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2ECC71),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      'Accept',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Decline Button
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _handleRequest(
                                      context,
                                      bookingId,
                                      'decline',
                                      data,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFE53935),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      'Decline',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}