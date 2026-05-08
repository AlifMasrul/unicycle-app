import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'manage_users_widgets.dart';

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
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
                'Manage Users',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            // Search Bar
            UserSearchBar(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
            ),

            // Users List
            Expanded(
              child: _buildUsersList(),
            ),
          ],
        ),
      ),
    );
  }

  // ========== USERS LIST ==========

  Widget _buildUsersList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'user')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const UsersLoadingState();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyUsersState();
        }

        // Filter by search query
        final users = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) || email.contains(_searchQuery);
        }).toList();

        if (users.isEmpty) {
          return const EmptyUsersState();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final doc = users[index];
            final data = doc.data() as Map<String, dynamic>;

            return UserCard(
              name: data['name'] ?? 'Unknown User',
              email: data['email'] ?? 'No email',
              points: data['points'] ?? 0,
              totalRecycled: data['total_items_recycled'] ?? 0,
              isActive: (data['status'] ?? 'active') == 'active',
              onToggleStatus: () => _toggleUserStatus(
                doc.id,
                data['name'] ?? 'Unknown User',
                (data['status'] ?? 'active') == 'active',
              ),
              onViewDetails: () => _showUserDetails(doc.id, data), // ← Connected!
            );
          },
        );
      },
    );
  }

  // ========== TOGGLE USER STATUS ==========

  Future<void> _toggleUserStatus(
    String userId,
    String userName,
    bool isActive,
  ) async {
    final action = isActive ? 'block' : 'unblock';
    final newStatus = isActive ? 'blocked' : 'active';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              isActive ? Icons.block : Icons.check_circle,
              color: isActive ? Colors.red : const Color(0xFF2ECC71),
            ),
            const SizedBox(width: 12),
            Text('${action[0].toUpperCase()}${action.substring(1)} User'),
          ],
        ),
        content: Text(
          'Are you sure you want to $action "$userName"?',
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
              backgroundColor: isActive ? Colors.red : const Color(0xFF2ECC71),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(action[0].toUpperCase() + action.substring(1)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update({'status': newStatus});

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 12),
                  Text('User ${action}ed successfully!'),
                ],
              ),
              backgroundColor: const Color(0xFF2ECC71),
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

  // ========== SHOW USER DETAILS ==========

  void _showUserDetails(String userId, Map<String, dynamic> userData) {
    showDialog(
      context: context,
      builder: (context) => UserDetailsDialog(
        userId: userId,
        userData: userData,
      ),
    );
  }
}