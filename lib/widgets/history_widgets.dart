import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../theme/app_styles.dart';

// ============================================================================
// SEARCH BAR WIDGET
// ============================================================================
class HistorySearchBar extends StatelessWidget {
  final Function(String) onChanged;
  
  const HistorySearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingHorizontal20,
      child: Container(
        decoration: AppDecorations.searchBarDecoration,
        child: TextField(
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: 'Search user or location...',
            hintStyle: AppTextStyles.smallText,
            prefixIcon: const Icon(Icons.search, color: AppColors.blue),
            border: InputBorder.none,
            contentPadding: AppSpacing.paddingAll16,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// FILTER TABS WIDGET
// ============================================================================
class HistoryFilterTabs extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onFilterSelected;
  
  const HistoryFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: ['All', 'Week', 'Month'].map((filter) {
        final isActive = selectedFilter == filter;
        return GestureDetector(
          onTap: () => onFilterSelected(filter),
          child: Container(
            margin: AppSpacing.marginHorizontal6,
            padding: AppSpacing.tabPadding,
            decoration: AppDecorations.tabDecoration(isActive),
            child: Text(
              filter,
              style: AppTextStyles.tabText(isActive),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ============================================================================
// HISTORY CARD WIDGET (Expandable)
// ============================================================================
class HistoryCard extends StatefulWidget {
  final Map<String, dynamic> data;
  
  const HistoryCard({super.key, required this.data});

  @override
  State<HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<HistoryCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final completedAt = data['completed_at'] as Timestamp?;
    final date = completedAt?.toDate();
    final points = data['points_earned'] ?? 0;
    final location = data['dropoff_point_name'] ?? 'Unknown';
    final totalWeight = data['total_weight'] ?? '0 kg';

    return Container(
      margin: AppSpacing.marginBottom12,
      decoration: AppDecorations.cardDecoration,
      child: Column(
        children: [
          // Main Card Content
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row (Date + Points)
                _buildCardHeader(date, points),
                const SizedBox(height: AppSizes.spacing12),
                
                // User Name
                _buildUserName(data['user_id']),
                const SizedBox(height: AppSizes.spacing8),
                
                // Location
                _buildInfoRow(Icons.location_on, location, AppColors.green),
                const SizedBox(height: AppSizes.spacing8),
                
                // Total Weight
                _buildInfoRow(Icons.scale, totalWeight, AppColors.purple),
              ],
            ),
          ),

          // Expandable Weight Breakdown
          if (_isExpanded) _buildWeightBreakdown(data),

          // Expand/Collapse Button
          _buildExpandButton(),
        ],
      ),
    );
  }

  // Header with date and points badge
  Widget _buildCardHeader(DateTime? date, int points) {
    return Row(
      children: [
        // Calendar Icon
        Container(
          padding: const EdgeInsets.all(10),
          decoration: AppDecorations.iconContainer(AppColors.blue),
          child: const Icon(
            Icons.calendar_today,
            color: AppColors.blue,
            size: AppSizes.iconMedium,
          ),
        ),
        const SizedBox(width: AppSizes.spacing12),
        
        // Date and Time
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date != null 
                  ? '${date.day}/${date.month}/${date.year}' 
                  : 'N/A',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                date != null 
                  ? '${date.hour}:${date.minute.toString().padLeft(2, '0')}' 
                  : '',
                style: AppTextStyles.smallText,
              ),
            ],
          ),
        ),
        
        // Points Badge
        Container(
          padding: AppSpacing.smallButtonPadding,
          decoration: AppDecorations.pointsBadgeDecoration,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars, color: AppColors.white, size: AppSizes.iconSmall),
              const SizedBox(width: 4),
              Text('$points pts', style: AppTextStyles.badgeText),
            ],
          ),
        ),
      ],
    );
  }

  // User Name (fetched from Firestore)
  Widget _buildUserName(String? userId) {
    if (userId == null) {
      return _buildInfoRow(Icons.person, 'Unknown User', AppColors.blue);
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
        return _buildInfoRow(Icons.person, userName, AppColors.blue);
      },
    );
  }

  // Info row with icon
  Widget _buildInfoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: AppSizes.iconSmall, color: color),
        const SizedBox(width: AppSizes.spacing8),
        Expanded(
          child: Text(text, style: AppTextStyles.bodyText),
        ),
      ],
    );
  }

  // Weight Breakdown Section
  Widget _buildWeightBreakdown(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Divider
          Container(height: AppSizes.dividerHeight, color: AppColors.borderGray),
          const SizedBox(height: AppSizes.spacing16),
          
          // Title
          Text('Weight Breakdown:', style: AppTextStyles.bodyTextBold),
          const SizedBox(height: AppSizes.spacing12),
          
          // Weight Rows
          _buildWeightRow('Plastic', data['plastic_weight'] ?? '0 kg', AppColors.red),
          const SizedBox(height: AppSizes.spacing8),
          _buildWeightRow('Paper', data['paper_weight'] ?? '0 kg', AppColors.orange),
          const SizedBox(height: AppSizes.spacing8),
          _buildWeightRow('Metal', data['metal_weight'] ?? '0 kg', AppColors.textGray),
          const SizedBox(height: AppSizes.spacing8),
          _buildWeightRow('Electronic', data['electronic_weight'] ?? '0 kg', AppColors.blue),
        ],
      ),
    );
  }

  // Weight Row with color bar
  Widget _buildWeightRow(String label, String weight, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppSizes.spacing12),
        Expanded(child: Text(label, style: AppTextStyles.bodyText)),
        Text(weight, style: AppTextStyles.bodyTextBold),
      ],
    );
  }

  // Expand/Collapse Button
  Widget _buildExpandButton() {
    return InkWell(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppDecorations.expandButtonDecoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isExpanded ? 'See less' : 'See more',
              style: AppTextStyles.expandText,
            ),
            const SizedBox(width: 4),
            Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: AppColors.blue,
              size: AppSizes.iconMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EMPTY STATE WIDGET
// ============================================================================
class EmptyHistoryState extends StatelessWidget {
  final String message;
  final IconData icon;
  
  const EmptyHistoryState({
    super.key,
    required this.message,
    this.icon = Icons.history_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: AppColors.white.withOpacity(0.5),
          ),
          const SizedBox(height: AppSizes.spacing16),
          Text(
            message,
            style: AppTextStyles.bodyText.copyWith(
              color: AppColors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}