import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/common_widgets.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  // ========== STATE VARIABLES ==========
  String _selectedFilter = 'All'; // All, Week, Month
  String _searchQuery = '';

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
            const PageTitle(title: 'Recycling History'),
            const SizedBox(height: 20),
            
            // Search Bar
            CommonSearchBar(
              hintText: 'Search user or location...',
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            ),
            const SizedBox(height: 12),

            // Filter Tabs
            FilterTabs(
              filters: const ['All', 'Week', 'Month'],
              selectedFilter: _selectedFilter,
              onFilterSelected: (filter) => setState(() => _selectedFilter = filter),
            ),
            const SizedBox(height: 12),

            // History List
            Expanded(child: _buildHistoryList()),
          ],
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========

  Widget _buildHistoryList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_bookings')
          .where('status', isEqualTo: 'completed')
          .orderBy('completed_at', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(message: 'No completed pickups yet');
        }

        // Filter documents
        final filteredDocs = _filterDocuments(snapshot.data!.docs);

        if (filteredDocs.isEmpty) {
          return const EmptyState(
            message: 'No results found',
            icon: Icons.search_off,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final data = filteredDocs[index].data() as Map<String, dynamic>;
            return _HistoryCard(data: data);
          },
        );
      },
    );
  }

  // ========== LOGIC ONLY ==========

  List<QueryDocumentSnapshot> _filterDocuments(List<QueryDocumentSnapshot> docs) {
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;

      // Time filter
      if (_selectedFilter != 'All') {
        final completedAt = data['completed_at'] as Timestamp?;
        if (completedAt == null) return false;

        final completedDate = completedAt.toDate();
        final daysDiff = DateTime.now().difference(completedDate).inDays;

        if (_selectedFilter == 'Week' && daysDiff > 7) return false;
        if (_selectedFilter == 'Month' && daysDiff > 30) return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final location = (data['dropoff_point_name'] ?? '').toString().toLowerCase();
        if (!location.contains(_searchQuery)) return false;
      }

      return true;
    }).toList();
  }
}

// ============================================================================
// HISTORY CARD - Expandable card
// ============================================================================
class _HistoryCard extends StatefulWidget {
  final Map<String, dynamic> data;

  const _HistoryCard({required this.data});

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final completedAt = data['completed_at'] as Timestamp?;
    final date = completedAt?.toDate();
    final userId = data['user_id'];
    final location = data['dropoff_point_name'] ?? 'Unknown';
    final totalWeight = data['total_weight'] ?? '0 kg';
    final points = data['points_earned'] ?? 0;

    return WhiteCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Main Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Date + Points)
                Row(
                  children: [
                    const IconContainer(
                      icon: Icons.calendar_today,
                      color: Color(0xFF3498DB),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            date != null
                                ? '${date.day}/${date.month}/${date.year}'
                                : 'N/A',
                            style: const TextStyle(
                              color: Color(0xFF2C3E50),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            date != null
                                ? '${date.hour}:${date.minute.toString().padLeft(2, '0')}'
                                : '',
                            style: const TextStyle(
                              color: Color(0xFF95A5A6),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PointsBadge(points: points),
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
                const SizedBox(height: 8),

                // Total Weight
                InfoRow(
                  icon: Icons.scale,
                  text: totalWeight,
                  color: const Color(0xFF9B59B6),
                ),
              ],
            ),
          ),

          // Expandable Weight Breakdown
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 1, color: const Color(0xFFECF0F1)),
                  const SizedBox(height: 16),
                  const Text(
                    'Weight Breakdown:',
                    style: TextStyle(
                      color: Color(0xFF2C3E50),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  WeightRow(
                    label: 'Plastic',
                    weight: data['plastic_weight'] ?? '0 kg',
                    color: Colors.red,
                  ),
                  const SizedBox(height: 8),
                  WeightRow(
                    label: 'Paper',
                    weight: data['paper_weight'] ?? '0 kg',
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 8),
                  WeightRow(
                    label: 'Metal',
                    weight: data['metal_weight'] ?? '0 kg',
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  WeightRow(
                    label: 'Electronic',
                    weight: data['electronic_weight'] ?? '0 kg',
                    color: Colors.blue,
                  ),
                ],
              ),
            ),

          // Expand Button
          ExpandButton(
            isExpanded: _isExpanded,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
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
}