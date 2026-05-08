import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'activity_page_widgets.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2ECC71), Color(0xFF27AE60), Color(0xFF229954)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ONLY ONE HEADER - ActivityHeader already shows "History"
              ActivityHeader(
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),

              // Stats card directly (NO title here!)
              _buildStatsSummary(authService),
              const SizedBox(height: 16),

              // Filter tabs
              ActivityFilterTabs(
                selectedFilter: _selectedFilter,
                onFilterChanged: (filter) {
                  setState(() => _selectedFilter = filter);
                },
              ),
              const SizedBox(height: 16),

              // History list
              Expanded(
                child: _buildHistoryList(authService),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSummary(AuthService authService) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .where('user_id', isEqualTo: authService.currentUser!.uid)
          .where('status', isEqualTo: 'completed')
          .snapshots(),
      builder: (context, snapshot) {
        int totalPickups = 0;
        int totalPoints = 0;
        double totalWeight = 0.0;

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          totalPickups = snapshot.data!.docs.length;
          
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            
            // Points
            final points = data['points_earned'];
            if (points is int) {
              totalPoints += points;
            } else if (points is String) {
              totalPoints += int.tryParse(points) ?? 0;
            }
            
            // Weight - Try multiple formats
            final itemWeights = data['item_weights'];
            if (itemWeights != null && itemWeights is Map) {
              // Format 1: Nested map
              itemWeights.forEach((key, value) {
                totalWeight += _toDouble(value);
              });
            } else {
              // Format 2: Individual fields
              totalWeight += _toDouble(data['plastic_weight']);
              totalWeight += _toDouble(data['paper_weight']);
              totalWeight += _toDouble(data['metal_weight']);
              totalWeight += _toDouble(data['electronic_weight']);
              
              // Fallback: total_weight field
              if (totalWeight == 0.0) {
                totalWeight += _toDouble(data['total_weight']);
              }
            }
          }
        }

        return StatsSummaryCard(
          totalPickups: totalPickups,
          totalPoints: totalPoints,
          totalWeight: totalWeight,
        );
      },
    );
  }

  Widget _buildHistoryList(AuthService authService) {
    Query query = FirebaseFirestore.instance
        .collection('user_bookings')
        .where('user_id', isEqualTo: authService.currentUser!.uid);

    if (_selectedFilter == 'completed') {
      query = query.where('status', isEqualTo: 'completed');
    } else if (_selectedFilter == 'pending') {
      query = query.where('status', whereIn: ['pending', 'accepted']);
    }

    query = query.orderBy('date', descending: true).limit(50);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.white),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyHistoryState();
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildHistoryItem(data);
          },
        );
      },
    );
  }

  // Helper function to convert any value to double
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Widget _buildHistoryItem(Map<String, dynamic> data) {
    final status = data['status'] ?? 'pending';
    final location = data['dropoff_point_name'] ?? 'Unknown Location';
    final pointsEarned = data['points_earned'] ?? 0;
    final items = List<String>.from(data['items_to_recycle'] ?? []);
    final isCompleted = status == 'completed';
    
    // Build item_weights map from individual weight fields
    Map<String, dynamic>? itemWeights;
    
    // First, try to get nested map
    if (data['item_weights'] != null && data['item_weights'] is Map) {
      itemWeights = data['item_weights'] as Map<String, dynamic>;
    } else if (data['weights'] != null && data['weights'] is Map) {
      itemWeights = data['weights'] as Map<String, dynamic>;
    } else {
      // Build from individual fields: plastic_weight, paper_weight, etc.
      Map<String, dynamic> tempWeights = {};
      
      if (data['plastic_weight'] != null) {
        final weight = _toDouble(data['plastic_weight']);
        if (weight > 0) tempWeights['Plastic'] = weight;
      }
      if (data['paper_weight'] != null) {
        final weight = _toDouble(data['paper_weight']);
        if (weight > 0) tempWeights['Paper'] = weight;
      }
      if (data['metal_weight'] != null) {
        final weight = _toDouble(data['metal_weight']);
        if (weight > 0) tempWeights['Metal'] = weight;
      }
      if (data['electronic_weight'] != null) {
        final weight = _toDouble(data['electronic_weight']);
        if (weight > 0) tempWeights['Electronic'] = weight;
      }
      
      if (tempWeights.isNotEmpty) {
        itemWeights = tempWeights;
      }
    }
    
    // Debug print
    print('🔍 DEBUG for $location:');
    print('  plastic_weight field: ${data['plastic_weight']} (${data['plastic_weight'].runtimeType})');
    print('  paper_weight field: ${data['paper_weight']} (${data['paper_weight'].runtimeType})');
    print('  Built itemWeights: $itemWeights');
    print('---');

    // Date
    String date = 'N/A';
    try {
      if (data['date'] != null) {
        if (data['date'] is Timestamp) {
          date = _formatDate((data['date'] as Timestamp).toDate());
        } else if (data['date'] is String) {
          date = data['date'] as String;
        }
      }
    } catch (e) {
      date = 'N/A';
    }

    // Time
    String time = 'N/A';
    try {
      if (data['time'] != null) {
        if (data['time'] is Timestamp) {
          time = _formatTime((data['time'] as Timestamp).toDate());
        } else if (data['time'] is String) {
          time = data['time'] as String;
        }
      }
    } catch (e) {
      time = 'N/A';
    }

    return HistoryItemCard(
      location: location,
      date: date,
      time: time,
      status: status,
      pointsEarned: pointsEarned,
      items: items,
      statusColor: _getStatusColor(status),
      showSeeMore: isCompleted, // ← Show for ALL completed pickups
      onSeeMore: () => _showWeightDetails(context, itemWeights, location),
    );
  }

  void _showWeightDetails(BuildContext context, Map<String, dynamic>? weights, String location) {
    if (weights == null || weights.isEmpty) {
      // Show message if no weight data
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.info_outline, color: Colors.orange, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('No Weight Data', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Weight details are not available for this pickup.',
                style: TextStyle(color: Colors.grey[700], fontSize: 15),
              ),
              const SizedBox(height: 8),
              Text(
                'The worker needs to record item weights when completing the pickup.',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      return;
    }

    double totalWeight = 0.0;
    weights.forEach((key, value) {
      totalWeight += _toDouble(value);
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.scale, color: Color(0xFF2ECC71), size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Weight Details', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(location, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            ...weights.entries.map((entry) {
              final item = entry.key;
              final weightValue = _toDouble(entry.value);

              final color = _getItemColor(item);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${weightValue.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        color: Color(0xFF2C3E50),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total Weight',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ),
                Text(
                  '${totalWeight.toStringAsFixed(2)} kg',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2ECC71),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Color(0xFF2ECC71), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': return const Color(0xFF2ECC71);
      case 'accepted': return const Color(0xFF3498DB);
      case 'pending': return const Color(0xFFF39C12);
      case 'rejected': return const Color(0xFFE74C3C);
      default: return Colors.grey;
    }
  }

  Color _getItemColor(String item) {
    switch (item.toLowerCase()) {
      case 'plastic': return Colors.red;
      case 'paper': return Colors.orange;
      case 'metal': return Colors.grey;
      case 'electronic': return Colors.blue;
      default: return Colors.green;
    }
  }
}