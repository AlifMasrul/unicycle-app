import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'voucher_page_widgets.dart';
import 'voucher_detail_page.dart';

class MyVouchersPage extends StatelessWidget {
  const MyVouchersPage({super.key});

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
              MyVouchersHeader(onBack: () => Navigator.pop(context)),
              const SizedBox(height: 16),
              Expanded(child: _buildVouchersList(context, authService)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVouchersList(BuildContext context, AuthService authService) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_vouchers')
          .where('user_id', isEqualTo: authService.currentUser!.uid)
          .where('status', isEqualTo: 'active')
          .orderBy('redeemed_at', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyVouchersState();
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return MyVoucherCard(
              title: data['voucher_title'] ?? 'Voucher',
              description: data['voucher_description'] ?? 'No description',
              code: data['voucher_code'] ?? 'N/A',
              pointsSpent: data['points_spent'] ?? 0,
              imageUrl: data['voucher_image_url'],
              onClaim: () => _onClaimPressed(context, doc.id, data),
            );
          },
        );
      },
    );
  }

  Future<void> _onClaimPressed(
    BuildContext context,
    String voucherId,
    Map<String, dynamic> data,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.redeem, color: Color(0xFF2ECC71)),
            SizedBox(width: 10),
            Text('Claim Voucher?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data['voucher_title'] ?? 'Voucher',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            const SizedBox(height: 8),
            Text(
              'Your voucher code will be revealed. Once you close the code page, this voucher will be automatically removed from your list.',
              style: TextStyle(color: Colors.grey[600], fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF39C12).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF39C12).withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFFF39C12), size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Make sure to use or screenshot the code before closing!',
                      style: TextStyle(color: Color(0xFFF39C12), fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.redeem, size: 18),
            label: const Text('Yes, Claim It!', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (context.mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VoucherDetailPage(voucherId: voucherId, voucherData: data),
        ),
      );
    }
  }
}