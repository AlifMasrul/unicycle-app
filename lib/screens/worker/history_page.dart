import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedStatus = 'all'; // Filter state

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    if (date is Timestamp) {
      final dt = date.toDate();
      return '${dt.day}/${dt.month}/${dt.year}';
    }
    return 'N/A';
  }

  String _formatTime(dynamic time) {
    if (time == null) return 'N/A';
    if (time is Timestamp) {
      final dt = time.toDate();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return 'N/A';
  }

  Stream<QuerySnapshot> _getFilteredStream() {
    if (_selectedStatus == 'all') {
      return FirebaseFirestore.instance
          .collection('user_bookings')
          .snapshots();
    } else {
      return FirebaseFirestore.instance
          .collection('user_bookings')
          .where('status', isEqualTo: _selectedStatus)
          .snapshots();
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF39C12);
      case 'accepted':
        return const Color(0xFF3498DB);
      case 'completed':
        return const Color(0xFF2ECC71);
      case 'rejected':
        return const Color(0xFFE74C3C);
      default:
        return const Color(0xFF95A5A6);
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
            Color(0xFF3498DB),  // Bright blue (same as home)
            Color(0xFF2980B9),  // Medium blue (same as home)
            Color(0xFF1F618D),  // Deep blue (same as home)
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header matching home page style
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.history,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Pickup History',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All', 'all'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Pending', 'pending'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Accepted', 'accepted'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Completed', 'completed'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Rejected', 'rejected'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Stats Summary Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: StreamBuilder<QuerySnapshot>(
                stream: _getFilteredStream(),
                builder: (context, snapshot) {
                  int count = 0;
                  double totalWeight = 0.0;
                  int totalPoints = 0;

                  if (snapshot.hasData) {
                    count = snapshot.data!.docs.length;
                    for (var doc in snapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      totalWeight += _parseWeightValue(data['total_weight']);
                      totalPoints += (data['points_earned'] ?? 0) as int;
                    }
                  }

                  String statusLabel = _selectedStatus == 'all' ? 'Total' : _selectedStatus.toUpperCase();

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Icons.recycling,
                          count.toString(),
                          statusLabel,
                          _getStatusColor(_selectedStatus),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[300],
                        ),
                        _buildStatItem(
                          Icons.scale,
                          '${totalWeight.toStringAsFixed(1)}kg',
                          'Weight',
                          const Color(0xFF3498DB),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[300],
                        ),
                        _buildStatItem(
                          Icons.stars,
                          totalPoints.toString(),
                          'Points',
                          const Color(0xFFF39C12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Pickups list
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getFilteredStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.inbox_outlined,
                              color: Colors.white,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _selectedStatus == 'all' 
                                  ? 'No pickups yet'
                                  : 'No $_selectedStatus pickups',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final pickups = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: pickups.length,
                    itemBuilder: (context, index) {
                      final doc = pickups[index];
                      final data = doc.data() as Map<String, dynamic>;
                      
                      return HistoryCard(
                        data: data,
                        formatDate: _formatDate,
                        formatTime: _formatTime,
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

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedStatus == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = value;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFF3498DB),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF2C3E50),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  double _parseWeightValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is String) {
      String cleaned = value.replaceAll('kg', '').replaceAll('KG', '').trim();
      return double.tryParse(cleaned) ?? 0.0;
    }
    if (value is num) return value.toDouble();
    return 0.0;
  }
}

class HistoryCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final String Function(dynamic) formatDate;
  final String Function(dynamic) formatTime;

  const HistoryCard({
    super.key,
    required this.data,
    required this.formatDate,
    required this.formatTime,
  });

  @override
  State<HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<HistoryCard> {
  bool _isExpanded = false;

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF39C12);
      case 'accepted':
        return const Color(0xFF3498DB);
      case 'completed':
        return const Color(0xFF2ECC71);
      case 'rejected':
        return const Color(0xFFE74C3C);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'accepted':
        return Icons.check_circle_outline;
      case 'completed':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timestamp = widget.data['completed_at'] ?? widget.data['booked_at'];
    final userId = widget.data['user_id'];
    final status = widget.data['status'] ?? 'pending';
    
    // Parse all weights
    String totalWeight = _parseWeight(widget.data['total_weight']);
    final pointsEarned = widget.data['points_earned'] ?? 0;
    String plasticWeight = _parseWeight(widget.data['plastic_weight']);
    String paperWeight = _parseWeight(widget.data['paper_weight']);
    String metalWeight = _parseWeight(widget.data['metal_weight']);
    String electronicWeight = _parseWeight(widget.data['electronic_weight']);

    final location = widget.data['dropoff_point_name'] ?? 'Unknown Location';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            setState(() => _isExpanded = !_isExpanded);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header Row
                Row(
                  children: [
                    // Status Icon
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _getStatusIcon(status),
                        color: _getStatusColor(status),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Date & Time
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.formatDate(timestamp),
                            style: const TextStyle(
                              color: Color(0xFF2C3E50),
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.formatTime(timestamp),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Weight & Points
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.scale, size: 14, color: Color(0xFF3498DB)),
                            const SizedBox(width: 4),
                            Text(
                              totalWeight,
                              style: const TextStyle(
                                color: Color(0xFF2C3E50),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.stars, size: 14, color: Color(0xFFF39C12)),
                            const SizedBox(width: 4),
                            Text(
                              '$pointsEarned pts',
                              style: const TextStyle(
                                color: Color(0xFF2C3E50),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(width: 8),

                    // Expand Icon
                    Icon(
                      _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.grey[400],
                      size: 24,
                    ),
                  ],
                ),

                // Expanded Details
                if (_isExpanded) ...[
                  const Divider(height: 24),
                  
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _getStatusColor(status)),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // User Info
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(userId)
                        .snapshots(),
                    builder: (context, userSnapshot) {
                      String displayName = 'Loading...';
                      String displayEmail = '';
                      
                      if (userSnapshot.hasData && userSnapshot.data!.exists) {
                        final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
                        displayName = userData?['name'] ?? 'Unknown User';
                        displayEmail = userData?['email'] ?? '';
                      }

                      return Column(
                        children: [
                          _buildDetailRow(Icons.person, 'User', displayName),
                          if (displayEmail.isNotEmpty)
                            _buildDetailRow(Icons.email, 'Email', displayEmail),
                        ],
                      );
                    },
                  ),
                  
                  _buildDetailRow(Icons.location_on, 'Location', location),
                  
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.category, size: 16, color: Color(0xFF7F8C8D)),
                            SizedBox(width: 8),
                            Text(
                              'Weight Breakdown',
                              style: TextStyle(
                                color: Color(0xFF2C3E50),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        _buildWeightRow('Plastic', plasticWeight, Icons.water_drop, Colors.red),
                        const SizedBox(height: 8),
                        _buildWeightRow('Paper', paperWeight, Icons.description, Colors.orange),
                        const SizedBox(height: 8),
                        _buildWeightRow('Metal', metalWeight, Icons.build, Colors.grey),
                        const SizedBox(height: 8),
                        _buildWeightRow('Electronic', electronicWeight, Icons.devices, Colors.blue),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7F8C8D)),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF2C3E50),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightRow(String label, String weight, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 12,
            ),
          ),
        ),
        Text(
          weight,
          style: const TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Helper method to parse weight (handles both String and double)
  String _parseWeight(dynamic value) {
    if (value == null) return '0.0 kg';
    if (value is String) return value;
    if (value is num) return '${value.toStringAsFixed(1)} kg';
    return '0.0 kg';
  }
}