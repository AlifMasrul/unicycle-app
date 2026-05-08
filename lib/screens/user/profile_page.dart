import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import 'edit_profile_page.dart';
import 'profile_page_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2ECC71), Color(0xFF27AE60), Color(0xFF229954)],
        ),
      ),
      child: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: authService.getUserStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const ProfileLoadingState();
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>?;
            
            // Extract user data
            final name = userData?['name'] ?? 'User';
            final email = userData?['email'] ?? '';
            final phone = userData?['phone'] ?? 'Not set';
            final points = userData?['points'] ?? 0;
            final totalRecycle = userData?['total_items_recycled'] ?? 0;
            final createdAt = userData?['created_at'] as Timestamp?;
            final profileImageUrl = userData?['profile_image'] as String?;
            final gender = userData?['gender'] as String?;

            // Format member since date
            String memberSince = 'N/A';
            if (createdAt != null) {
              try {
                final date = createdAt.toDate();
                memberSince = DateFormat('dd MMM yyyy').format(date);
              } catch (e) {
                memberSince = 'N/A';
              }
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile Header Card
                  ProfileHeaderCard(
                    name: name,
                    email: email,
                    profileImageUrl: profileImageUrl,
                    onEditProfile: () => _navigateToEditProfile(context),
                  ),
                  const SizedBox(height: 20),

                  // Stats Card
                  StatsCard(
                    points: points,
                    totalRecycled: totalRecycle,
                  ),
                  const SizedBox(height: 20),

                  // Personal Info Card
                  InfoCard(
                    phone: phone,
                    gender: gender,
                    memberSince: memberSince,
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  _buildActionButtons(context, authService),
                  
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========

  Widget _buildActionButtons(BuildContext context, AuthService authService) {
    return Column(
      children: [
        // Edit Profile Button
        ActionButton(
          icon: Icons.edit,
          label: 'Edit Profile',
          color: const Color(0xFF3498DB),
          onTap: () => _navigateToEditProfile(context),
        ),

        // Logout Button
        ActionButton(
          icon: Icons.logout,
          label: 'Logout',
          color: const Color(0xFFE74C3C),
          isDestructive: true,
          onTap: () => _showLogoutDialog(context, authService),
        ),
      ],
    );
  }

  // ========== NAVIGATION ==========

  void _navigateToEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfilePage(),
      ),
    );
  }

  // ========== LOGOUT ==========

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Color(0xFFE74C3C)),
            SizedBox(width: 12),
            Text('Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              
              try {
                await authService.logout(); // ← Changed back to signOut()
                
                if (context.mounted) {
                  // Navigate to login and remove all previous routes
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Logout failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE74C3C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}