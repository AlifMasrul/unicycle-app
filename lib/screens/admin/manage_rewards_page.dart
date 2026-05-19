import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'manage_rewards_widgets.dart';
import 'add_voucher_page.dart';
import 'edit_voucher_page.dart';

class ManageRewardsPage extends StatefulWidget {
  const ManageRewardsPage({super.key});

  @override
  State<ManageRewardsPage> createState() => _ManageRewardsPageState();
}

class _ManageRewardsPageState extends State<ManageRewardsPage> {
  // ========== STATE VARIABLES ==========
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
                  'Manage Rewards',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // Search Bar
              RewardSearchBar(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _searchQuery = value.toLowerCase());
                },
              ),

              // Rewards List
              Expanded(
                child: _buildRewardsList(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddReward,
        backgroundColor: const Color(0xFF2ECC71),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Reward',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ========== REWARDS LIST ==========

  Widget _buildRewardsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('vouchers').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const RewardsLoadingState();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyRewardsState();
        }

        // Filter by search query
        final rewards = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final title = (data['title'] ?? '').toString().toLowerCase(); // ← Changed to 'title'
          final description = (data['description'] ?? '').toString().toLowerCase();
          return title.contains(_searchQuery) || description.contains(_searchQuery);
        }).toList();

        if (rewards.isEmpty) {
          return const EmptyRewardsState();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: rewards.length,
          itemBuilder: (context, index) {
            final doc = rewards[index];
            final data = doc.data() as Map<String, dynamic>;

            return RewardCard(
              name: data['title'] ?? 'Unknown Reward', // ← Fixed: title instead of name
              description: data['description'] ?? 'No description',
              pointsRequired: data['points_required'] ?? 0,
              imageUrl: data['image_url'], // ← Image URL from Firestore
              onEdit: () => _navigateToEditReward(doc.id),
              onDelete: () => _deleteReward(doc.id, data['title'] ?? 'Unknown Reward'), // ← Fixed: title
            );
          },
        );
      },
    );
  }

  // ========== NAVIGATION ==========

  void _navigateToAddReward() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddVoucherPage()),
    );
  }

  void _navigateToEditReward(String voucherId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditVoucherPage(voucherId: voucherId),
      ),
    );
  }

  // ========== DELETE REWARD ==========

  Future<void> _deleteReward(String voucherId, String voucherName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 12),
            Text('Delete Reward'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "$voucherName"?\n\nThis action cannot be undone.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('vouchers')
            .doc(voucherId)
            .delete();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Reward deleted successfully!'),
                ],
              ),
              backgroundColor: Color(0xFF2ECC71),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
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
  }
}