import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/common_widgets.dart';
import 'rewards_page_widgets.dart';
import 'my_vouchers_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  // ========== BUILD (LAYOUT ONLY) ==========

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2ECC71), Color(0xFF27AE60), Color(0xFF229954)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Title (uses common_widgets.dart)
            const PageTitle(title: 'Point Redemption'),
            const SizedBox(height: 20),

            // User Points Badge
            StreamBuilder<DocumentSnapshot>(
              stream: authService.getUserStream(),
              builder: (context, snapshot) {
                int points = 0;
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  points = data?['points'] ?? 0;
                }

                return UserPointsBadge(points: points);
              },
            ),
            const SizedBox(height: 16),

            // My Vouchers Button
            MyVouchersButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyVouchersPage()),
                );
              },
            ),
            const SizedBox(height: 24),

            // Section Header
            const SectionHeader(
              title: 'Available Rewards',
              subtitle: 'Redeem your points for rewards',
            ),
            const SizedBox(height: 16),

            // Vouchers List
            Expanded(
              child: _buildVouchersList(context, authService),
            ),
          ],
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========

  Widget _buildVouchersList(BuildContext context, AuthService authService) {
    return StreamBuilder<DocumentSnapshot>(
      stream: authService.getUserStream(),
      builder: (context, userSnapshot) {
        int userPoints = 0;
        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
          userPoints = userData?['points'] ?? 0;
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('vouchers')
              .where('available', isEqualTo: true)
              .orderBy('points_required')
              .snapshots(),
          builder: (context, voucherSnapshot) {
            if (voucherSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (!voucherSnapshot.hasData || voucherSnapshot.data!.docs.isEmpty) {
              return const EmptyVouchersState();
            }

            // Display vouchers
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: voucherSnapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final doc = voucherSnapshot.data!.docs[index];
                final data = doc.data() as Map<String, dynamic>;

                return VoucherCard(
                  title: data['title'] ?? 'Voucher',
                  description: data['description'] ?? 'No description',
                  imageUrl: data['image_url'], // Image from database
                  pointsRequired: data['points_required'] ?? 0,
                  userPoints: userPoints,
                  onRedeem: () => _redeemVoucher(
                    context,
                    doc.id,
                    data,
                    userPoints,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ========== LOGIC FUNCTIONS (NO UI) ==========

  Future<void> _redeemVoucher(
    BuildContext context,
    String voucherId,
    Map<String, dynamic> voucherData,
    int userPoints,
  ) async {
    final pointsRequired = voucherData['points_required'] ?? 0;
    final voucherTitle = voucherData['title'] ?? 'Voucher';

    // Check if user has enough points
    if (userPoints < pointsRequired) {
      _showError(
        context,
        'Not enough points! You need $pointsRequired points but only have $userPoints.',
      );
      return;
    }

    // Confirm redemption
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.card_giftcard, color: Color(0xFF2ECC71)),
            SizedBox(width: 12),
            Text('Redeem Voucher'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Redeem "$voucherTitle" for $pointsRequired points?'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Remaining points:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${userPoints - pointsRequired}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2ECC71),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF95A5A6)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Redeem',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final userId = authService.currentUser!.uid;

      // Generate unique voucher code
      final voucherCode =
          'UNITEN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      // Use batch to ensure atomic transaction
      final batch = FirebaseFirestore.instance.batch();

      // 1. Deduct points from user
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(userId);
      batch.update(userRef, {
        'points': FieldValue.increment(-pointsRequired),
      });

      // 2. Add voucher to user's collection
      final redemptionRef =
          FirebaseFirestore.instance.collection('user_vouchers').doc();
      batch.set(redemptionRef, {
        'user_id': userId,
        'voucher_id': voucherId,
        'voucher_title': voucherData['title'],
        'voucher_description': voucherData['description'],
        'voucher_image_url': voucherData['image_url'],
        'points_spent': pointsRequired,
        'voucher_code': voucherCode,
        'status': 'active',
        'redeemed_at': FieldValue.serverTimestamp(),
      });

      // Commit the batch
      await batch.commit();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Successfully redeemed "$voucherTitle"!\nCode: $voucherCode',
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF2ECC71),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );

        // Auto-navigate to My Vouchers page after 1 second
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyVouchersPage()),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showError(context, 'Error: $e');
      }
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFE74C3C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}