import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'recycling_history_widgets.dart';

class RecyclingHistoryPage extends StatefulWidget {
  const RecyclingHistoryPage({super.key});

  @override
  State<RecyclingHistoryPage> createState() => _RecyclingHistoryPageState();
}

class _RecyclingHistoryPageState extends State<RecyclingHistoryPage> {
  // ========== STATE VARIABLES ==========
  String _selectedStatus = 'all';
  Map<String, Map<String, dynamic>> _userCache = {}; // Cache user data

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667EEA), // Purple
            Color(0xFF764BA2), // Darker Purple
            Color(0xFF667EEA), // Purple
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Title
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Recycling History',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            // Filter Chips
            StatusFilterChips(
              selectedStatus: _selectedStatus,
              onStatusChanged: (status) {
                setState(() => _selectedStatus = status);
              },
            ),
            const SizedBox(height: 16),

            // Content
            Expanded(
              child: _buildHistoryList(),
            ),
          ],
        ),
      ),
    );
  }

  // ========== HISTORY LIST ==========

  Widget _buildHistoryList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _getHistoryStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const HistoryLoadingState();
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.white),
                  const SizedBox(height: 16),
                  const Text(
                    'Error Loading Data',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 80,
                  color: Colors.white.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  _selectedStatus == 'all' ? 'No History Found' : 'No ${_selectedStatus.toUpperCase()} Bookings',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedStatus == 'all' 
                      ? 'No recycling pickups yet'
                      : 'No pickups with status: $_selectedStatus',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        final bookings = snapshot.data!.docs;

        // Calculate totals
        int totalPickups = bookings.length;
        double totalWeight = 0.0;
        int totalPoints = 0;

        for (var doc in bookings) {
          final data = doc.data() as Map<String, dynamic>;
          totalWeight += _calculateTotalWeight(data);
          totalPoints += _toInt(data['points_earned']);
        }

        return Column(
          children: [
            // Stats Summary
            StatsSummaryCard(
              totalPickups: totalPickups,
              totalWeight: totalWeight,
              totalPoints: totalPoints,
            ),

            // History List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final doc = bookings[index];
                  final data = doc.data() as Map<String, dynamic>;

                  return FutureBuilder<Map<String, dynamic>>(
                    future: _getUserData(data['user_id']),
                    builder: (context, userSnapshot) {
                      final userData = userSnapshot.data ?? {};
                      final userName = userData['name'] ?? 'Unknown User';
                      final userEmail = userData['email'] ?? 'No email';

                      return HistoryCard(
                        userName: userName,
                        userEmail: userEmail,
                        status: data['status'] ?? 'pending',
                        date: _getDateTime(data),
                        address: data['dropoff_point_name'] ?? 'No location',
                        plasticWeight: _toDouble(data['plastic_weight']),
                        paperWeight: _toDouble(data['paper_weight']),
                        metalWeight: _toDouble(data['metal_weight']),
                        electronicWeight: _parseWeightString(data['electronic_weight']),
                        pointsEarned: _toInt(data['points_earned']),
                        onTap: () => _showDetailsDialog(context, data, userName, userEmail),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ========== GET USER DATA ==========

  Future<Map<String, dynamic>> _getUserData(String? userId) async {
    if (userId == null || userId.isEmpty) {
      return {};
    }

    // Check cache first
    if (_userCache.containsKey(userId)) {
      return _userCache[userId]!;
    }

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data() ?? {};
        _userCache[userId] = userData; // Cache it
        return userData;
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }

    return {};
  }

  // ========== GET HISTORY STREAM ==========

  Stream<QuerySnapshot> _getHistoryStream() {
    Query query = FirebaseFirestore.instance
        .collection('user_bookings');

    // Apply status filter
    if (_selectedStatus != 'all') {
      query = query.where('status', isEqualTo: _selectedStatus);
    }

    return query.snapshots();
  }

  // ========== CALCULATE TOTAL WEIGHT ==========

  double _calculateTotalWeight(Map<String, dynamic> data) {
    // Try to get from total_weight field first
    if (data['total_weight'] != null) {
      return _parseWeightString(data['total_weight']);
    }

    // Otherwise sum individual weights
    return _toDouble(data['plastic_weight']) +
        _toDouble(data['paper_weight']) +
        _toDouble(data['metal_weight']) +
        _parseWeightString(data['electronic_weight']);
  }

  // ========== PARSE WEIGHT STRING ==========

  double _parseWeightString(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Remove "kg" and convert to double
      String cleaned = value.replaceAll('kg', '').replaceAll('KG', '').trim();
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  // ========== SHOW DETAILS DIALOG ==========

  void _showDetailsDialog(
    BuildContext context,
    Map<String, dynamic> data,
    String userName,
    String userEmail,
  ) {
    final items = (data['items_to_recycle'] as List<dynamic>?)?.cast<String>() ?? [];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF667EEA)),
            SizedBox(width: 12),
            Text('Pickup Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('User', userName),
              _buildDetailRow('Email', userEmail),
              _buildDetailRow('Status', (data['status'] ?? 'pending').toUpperCase()),
              _buildDetailRow('Location', data['dropoff_point_name'] ?? 'No location'),
              _buildDetailRow('Date', _formatDate(data['date'])),
              _buildDetailRow('Time', _formatTimeField(data['time'])),
              const Divider(height: 24),
              const Text(
                'Items to Recycle:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $item'),
              )),
              const Divider(height: 24),
              const Text(
                'Weights:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildDetailRow('Plastic', '${_toDouble(data['plastic_weight'])} kg'),
              _buildDetailRow('Paper', '${_toDouble(data['paper_weight'])} kg'),
              _buildDetailRow('Metal', '${_toDouble(data['metal_weight'])} kg'),
              _buildDetailRow('Electronic', _formatWeight(data['electronic_weight'])),
              _buildDetailRow('Total', _formatWeight(data['total_weight'])),
              const Divider(height: 24),
              _buildDetailRow('Points Earned', '${_toInt(data['points_earned'])}'),
              if (data['booked_at'] != null)
                _buildDetailRow('Booked At', _formatTimestamp(data['booked_at'])),
              if (data['accepted_at'] != null)
                _buildDetailRow('Accepted At', _formatTimestamp(data['accepted_at'])),
              if (data['completed_at'] != null)
                _buildDetailRow('Completed At', _formatTimestamp(data['completed_at'])),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF667EEA)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========== HELPERS ==========

  DateTime _getDateTime(Map<String, dynamic> data) {
    // Try different timestamp fields
    final fields = ['booked_at', 'created_at', 'date'];
    
    for (final field in fields) {
      if (data[field] != null) {
        try {
          return (data[field] as Timestamp).toDate();
        } catch (e) {
          print('Error parsing $field: $e');
        }
      }
    }
    
    return DateTime.now();
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      final date = (timestamp as Timestamp).toDate();
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Invalid date';
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Not set';
    try {
      final dt = (date as Timestamp).toDate();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (e) {
      return 'Invalid date';
    }
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String _formatTimeField(dynamic time) {
    if (time == null) return 'Not set';
    if (time is String) return time;
    if (time is Timestamp) {
      final dt = time.toDate();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return 'Not set';
  }

  String _formatWeight(dynamic weight) {
    if (weight == null) return '0.0 kg';
    if (weight is String) return weight;
    if (weight is num) return '${weight.toStringAsFixed(1)} kg';
    return '0.0 kg';
  }
}