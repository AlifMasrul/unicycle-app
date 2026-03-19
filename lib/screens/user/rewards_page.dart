import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'my_vouchers_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Not enough points! You need $pointsRequired points but only have $userPoints.',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Confirm redemption
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Redeem Voucher'),
        content: Text(
          'Redeem "$voucherTitle" for $pointsRequired points?\n\nYour remaining points will be: ${userPoints - pointsRequired}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Redeem'),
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
            content: Text(
              '✅ Successfully redeemed "$voucherTitle"!\nVoucher Code: $voucherCode',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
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

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A5C3A),
            Color(0xFF12A862),
            Color(0xFF15C76E),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Title
            const Text(
              'Point Redemption',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // User Points Badge
            StreamBuilder<DocumentSnapshot>(
              stream: authService.getUserStream(),
              builder: (context, userSnapshot) {
                int userPoints = 0;
                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>?;
                  userPoints = userData?['points'] ?? 0;
                }

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Cycle Points: $userPoints',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // My Vouchers Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MyVouchersPage()),
                    );
                  },
                  icon: const Icon(Icons.card_giftcard),
                  label: const Text('My Vouchers'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Vouchers List
            Expanded(
              child: StreamBuilder<DocumentSnapshot>(
                stream: authService.getUserStream(),
                builder: (context, userSnapshot) {
                  int userPoints = 0;
                  if (userSnapshot.hasData && userSnapshot.data!.exists) {
                    final userData =
                        userSnapshot.data!.data() as Map<String, dynamic>?;
                    userPoints = userData?['points'] ?? 0;
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('vouchers')
                        .where('available', isEqualTo: true)
                        .orderBy('points_required')
                        .snapshots(),
                    builder: (context, voucherSnapshot) {
                      if (voucherSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      if (!voucherSnapshot.hasData ||
                          voucherSnapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text(
                            'No vouchers available yet',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        );
                      }

                      final vouchers = voucherSnapshot.data!.docs;

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: vouchers.length,
                        itemBuilder: (context, index) {
                          final doc = vouchers[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final voucherId = doc.id;
                          final title = data['title'] ?? 'Voucher';
                          final description = data['description'] ?? '';
                          final points = data['points_required'] ?? 0;
                          final imageUrl = data['image_url'];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D6B42),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                // Voucher Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        description,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Points: $points points',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      // Redeem Button
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () => _redeemVoucher(
                                            context,
                                            voucherId,
                                            data,
                                            userPoints,
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF2ECC71),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                          child: const Text(
                                            'Redeem',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Voucher Image
                                if (imageUrl != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      imageUrl,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          width: 100,
                                          height: 100,
                                          color: Colors.white.withOpacity(0.1),
                                          child: const Icon(
                                            Icons.image,
                                            color: Colors.white30,
                                            size: 40,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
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
}
