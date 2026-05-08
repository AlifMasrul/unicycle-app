import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'voucher_detail_page_widgets.dart';

class VoucherDetailPage extends StatefulWidget {
  final String voucherId;
  final Map<String, dynamic> voucherData;

  const VoucherDetailPage({
    super.key,
    required this.voucherId,
    required this.voucherData,
  });

  @override
  State<VoucherDetailPage> createState() => _VoucherDetailPageState();
}

class _VoucherDetailPageState extends State<VoucherDetailPage> {
  // ========== STATE VARIABLES ==========
  bool _isLoading = false;

  // ========== BUILD (LAYOUT ONLY) ==========

  @override
  Widget build(BuildContext context) {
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
              // Header
              VoucherDetailHeader(
                onBack: () => Navigator.pop(context),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Voucher Code Display (Large)
                      VoucherCodeDisplay(
                        code: widget.voucherData['voucher_code'] ?? 'N/A',
                        onCopy: _copyCode,
                      ),
                      const SizedBox(height: 20),

                      // Voucher Info
                      VoucherInfoSection(
                        title: widget.voucherData['voucher_title'] ?? 'Voucher',
                        description: widget.voucherData['voucher_description'] ?? 'No description',
                        pointsSpent: widget.voucherData['points_spent'] ?? 0,
                        imageUrl: widget.voucherData['voucher_image_url'],
                      ),
                      const SizedBox(height: 20),

                      // Instructions
                      const InstructionsCard(),
                      const SizedBox(height: 30),

                      // Delete Button
                      DeleteVoucherButton(
                        isLoading: _isLoading,
                        onPressed: _deleteVoucher,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========== LOGIC FUNCTIONS (NO UI) ==========

  Future<void> _copyCode() async {
    final code = widget.voucherData['voucher_code'] ?? '';
    await Clipboard.setData(ClipboardData(text: code));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('Code copied to clipboard!'),
            ],
          ),
          backgroundColor: const Color(0xFF2ECC71),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteVoucher() async {
    // Confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFE74C3C)),
            SizedBox(width: 12),
            Text('Delete Voucher?'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete this voucher?',
              style: TextStyle(fontSize: 15),
            ),
            SizedBox(height: 12),
            Text(
              '⚠️ This action cannot be undone!',
              style: TextStyle(
                color: Color(0xFFE74C3C),
                fontWeight: FontWeight.bold,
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
              backgroundColor: const Color(0xFFE74C3C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      // Delete voucher from Firestore
      await FirebaseFirestore.instance
          .collection('user_vouchers')
          .doc(widget.voucherId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Voucher deleted successfully!'),
              ],
            ),
            backgroundColor: const Color(0xFF2ECC71),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        // Go back to My Vouchers page
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFE74C3C),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }
}