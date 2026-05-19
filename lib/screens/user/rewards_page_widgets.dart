import 'package:flutter/material.dart';

class UserPointsBadge extends StatelessWidget {
  final int points;

  const UserPointsBadge({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.stars, color: Color(0xFFF39C12), size: 32),
          const SizedBox(width: 12),
          Column(
            children: [
              const Text(
                'Your Points',
                style: TextStyle(
                  color: Color(0xFF95A5A6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$points',
                style: const TextStyle(
                  color: Color(0xFF2C3E50),
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MyVouchersButton extends StatelessWidget {
  final VoidCallback onPressed;

  const MyVouchersButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.card_giftcard, size: 24),
          label: const Text(
            'My Vouchers',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white, width: 2),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

class VoucherCard extends StatelessWidget {
  final String title;
  final String description;
  final String? imageUrl;
  final int pointsRequired;
  final int userPoints;
  final VoidCallback onRedeem;

  const VoucherCard({
    super.key,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.pointsRequired,
    required this.userPoints,
    required this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    final canAfford = userPoints >= pointsRequired;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null && imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  Image.network(
                    imageUrl!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: canAfford
                                ? [const Color(0xFF2ECC71), const Color(0xFF27AE60)]
                                : [Colors.grey[400]!, Colors.grey[500]!],
                          ),
                        ),
                        child: const Icon(Icons.card_giftcard, color: Colors.white, size: 64),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: double.infinity,
                        height: 180,
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: canAfford ? const Color(0xFF2ECC71) : Colors.grey[600],
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(canAfford ? Icons.check_circle : Icons.lock,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            canAfford ? 'Available' : 'Locked',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (imageUrl == null || imageUrl!.isEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: canAfford
                                ? [const Color(0xFF2ECC71), const Color(0xFF27AE60)]
                                : [Colors.grey[400]!, Colors.grey[500]!],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.card_giftcard, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                                color: Color(0xFF2C3E50),
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.stars,
                                  size: 16,
                                  color: canAfford ? const Color(0xFFF39C12) : Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                '$pointsRequired pts',
                                style: TextStyle(
                                    color: canAfford ? const Color(0xFFF39C12) : Colors.grey,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (imageUrl == null || imageUrl!.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: canAfford
                              ? const Color(0xFF2ECC71).withOpacity(0.1)
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: canAfford ? const Color(0xFF2ECC71) : Colors.grey[400]!),
                        ),
                        child: Text(
                          canAfford ? 'Available' : 'Locked',
                          style: TextStyle(
                              color: canAfford ? const Color(0xFF2ECC71) : Colors.grey[600],
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  description,
                  style: TextStyle(color: Colors.grey[700], fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 16),

                Container(height: 1, color: Colors.grey[200]),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: canAfford ? onRedeem : null,
                    icon: Icon(canAfford ? Icons.check_circle : Icons.lock, size: 20),
                    label: Text(
                      canAfford ? 'Redeem Now' : 'Need ${pointsRequired - userPoints} more pts',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          canAfford ? const Color(0xFF2ECC71) : Colors.grey[300],
                      foregroundColor: canAfford ? Colors.white : Colors.grey[600],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: canAfford ? 2 : 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyVouchersState extends StatelessWidget {
  const EmptyVouchersState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.card_giftcard_outlined,
              size: 64, color: Colors.white.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('No vouchers available yet',
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16)),
          const SizedBox(height: 8),
          Text('Check back soon for rewards!',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const SectionHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.redeem, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
          ],
        ],
      ),
    );
  }
}