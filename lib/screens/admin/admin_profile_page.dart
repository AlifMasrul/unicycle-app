import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'admin_profile_widgets.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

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
        child: StreamBuilder<DocumentSnapshot>(
          stream: authService.getUserStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const ProfileLoadingState();
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>?;
            final name = userData?['name'] ?? 'Admin';
            final email = userData?['email'] ?? '';
            final role = userData?['role'] ?? 'admin';
            final userId = authService.currentUser?.uid ?? '';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile Header Card
                  ProfileHeaderCard(
                    name: name,
                    email: email,
                    role: role,
                  ),
                  const SizedBox(height: 24),

                  // Account Information Section
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Account Information',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // User ID Card
                  InfoCard(
                    icon: Icons.fingerprint,
                    label: 'User ID',
                    value: userId,
                    color: const Color(0xFF9B59B6),
                  ),
                  const SizedBox(height: 12),

                  // Email Card
                  InfoCard(
                    icon: Icons.email,
                    label: 'Email Address',
                    value: email,
                    color: const Color(0xFF3498DB),
                  ),
                  const SizedBox(height: 12),

                  // Role Card
                  InfoCard(
                    icon: Icons.admin_panel_settings,
                    label: 'Account Type',
                    value: role.toUpperCase(),
                    color: const Color(0xFF2ECC71),
                  ),
                  const SizedBox(height: 32),

                  // Actions Section
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Actions',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Logout Button
                  ActionButton(
                    icon: Icons.logout,
                    label: 'Logout',
                    color: const Color(0xFFE74C3C),
                    isDestructive: true,
                    onTap: () => _showLogoutDialog(context, authService),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ========== LOGOUT DIALOG ==========

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await authService.logout();
                // AuthWrapper stream handles navigation automatically
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Logout failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE74C3C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
