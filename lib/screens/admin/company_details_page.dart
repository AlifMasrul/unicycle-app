import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'company_details_widgets.dart';
import 'edit_company_page.dart';

class CompanyDetailsPage extends StatelessWidget {
  const CompanyDetailsPage({super.key});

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
                'Company Details',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            // Content
            Expanded(
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('companies') // ← Fixed: companies not company_settings
                    .doc('green_recycle_uniten') // ← Fixed: your actual doc ID
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CompanyLoadingState();
                  }

                  // Check if company details exist
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return CompanyEmptyState(
                      onSetup: () => _navigateToEdit(context, null),
                    );
                  }

                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  final companyName = data['company_name'] ?? 'Company Name';
                  final address = data['address'] ?? 'Not set';
                  final phone = data['contact_number'] ?? 'Not set';
                  final email = data['email'] ?? 'Not set';

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Company Info Card
                        CompanyInfoCard(
                          companyName: companyName,
                          address: address,
                          phone: phone,
                          email: email,
                          onEdit: () => _navigateToEdit(context, data),
                        ),
                        const SizedBox(height: 24),

                        // Details Section
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Contact Information',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Address Card
                        DetailCard(
                          icon: Icons.location_on,
                          label: 'Address',
                          value: address,
                          color: const Color(0xFF3498DB),
                        ),
                        const SizedBox(height: 12),

                        // Phone Card
                        DetailCard(
                          icon: Icons.phone,
                          label: 'Phone Number',
                          value: phone,
                          color: const Color(0xFF2ECC71),
                        ),
                        const SizedBox(height: 12),

                        // Email Card
                        DetailCard(
                          icon: Icons.email,
                          label: 'Email Address',
                          value: email,
                          color: const Color(0xFF9B59B6),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== NAVIGATION ==========

  void _navigateToEdit(BuildContext context, Map<String, dynamic>? currentData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCompanyPage(currentData: currentData),
      ),
    );
  }
}