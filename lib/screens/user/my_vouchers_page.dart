import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/common_widgets.dart';
import 'voucher_page_widgets.dart';
import 'voucher_detail_page.dart';

class MyVouchersPage extends StatelessWidget {
  const MyVouchersPage({super.key});

  // ========== BUILD (LAYOUT ONLY) ==========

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
              // Header (uses widget from my_vouchers_page_widgets.dart)
              MyVouchersHeader(
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 20),

              // Title (uses widget from common_widgets.dart)
              const PageTitle(title: 'My Vouchers'),
              const SizedBox(height: 20),

              // Vouchers List
              Expanded(
                child: _buildVouchersList(context, authService),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========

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
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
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
              onTap: () => _navigateToDetail(context, doc.id, data),
            );
          },
        );
      },
    );
  }

  // ========== LOGIC FUNCTIONS (NO UI) ==========

  void _navigateToDetail(
    BuildContext context,
    String voucherId,
    Map<String, dynamic> data,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VoucherDetailPage(
          voucherId: voucherId,
          voucherData: data,
        ),
      ),
    );
  }
}