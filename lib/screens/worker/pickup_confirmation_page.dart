import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PickupConfirmationPage extends StatefulWidget {
  final String bookingId;
  final Map<String, dynamic> bookingData;

  const PickupConfirmationPage({
    super.key,
    required this.bookingId,
    required this.bookingData,
  });

  @override
  State<PickupConfirmationPage> createState() => _PickupConfirmationPageState();
}

class _PickupConfirmationPageState extends State<PickupConfirmationPage> {
  final _formKey = GlobalKey<FormState>();
  final _plasticController = TextEditingController(text: '0.0');
  final _paperController = TextEditingController(text: '0.0');
  final _metalController = TextEditingController(text: '0.0');
  final _electronicController = TextEditingController(text: '0.0');
  
  bool _isLoading = false;

  @override
  void dispose() {
    _plasticController.dispose();
    _paperController.dispose();
    _metalController.dispose();
    _electronicController.dispose();
    super.dispose();
  }

  int _calculatePoints() {
    // Parse weights (in kg)
    final plastic = double.tryParse(_plasticController.text) ?? 0.0;
    final paper = double.tryParse(_paperController.text) ?? 0.0;
    final metal = double.tryParse(_metalController.text) ?? 0.0;
    final electronic = double.tryParse(_electronicController.text) ?? 0.0;

    // Calculate points
    // Plastic, Paper, Metal: 500g = 1 point → 1kg = 2 points
    // Electronic: 500g = 2 points → 1kg = 4 points
    int points = 0;
    points += (plastic * 2).round();
    points += (paper * 2).round();
    points += (metal * 2).round();
    points += (electronic * 4).round();

    return points;
  }

  double _calculateTotalWeight() {
    final plastic = double.tryParse(_plasticController.text) ?? 0.0;
    final paper = double.tryParse(_paperController.text) ?? 0.0;
    final metal = double.tryParse(_metalController.text) ?? 0.0;
    final electronic = double.tryParse(_electronicController.text) ?? 0.0;
    return plastic + paper + metal + electronic;
  }

  Future<void> _confirmPickup() async {
    if (!_formKey.currentState!.validate()) return;

    final totalWeight = _calculateTotalWeight();
    if (totalWeight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least one weight greater than 0'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final points = _calculatePoints();
    final userId = widget.bookingData['user_id'];

    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Pickup'),
        content: Text(
          'Total Weight: ${totalWeight.toStringAsFixed(2)} kg\n'
          'Points to Award: $points points\n\n'
          'Are you sure you want to complete this pickup?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'CONFIRM',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      // Update booking to completed
      await FirebaseFirestore.instance
          .collection('user_bookings')
          .doc(widget.bookingId)
          .update({
        'status': 'completed',
        'completed_at': FieldValue.serverTimestamp(),
        'total_weight': '${totalWeight.toStringAsFixed(2)} kg',
        'plastic_weight': '${_plasticController.text} kg',
        'paper_weight': '${_paperController.text} kg',
        'metal_weight': '${_metalController.text} kg',
        'electronic_weight': '${_electronicController.text} kg',
        'points_earned': points,
      });

      // Award points to user
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({
        'points': FieldValue.increment(points),
        'total_items_recycled': FieldValue.increment(1),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Pickup completed! $points points awarded to user.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Go back to status page
        Navigator.pop(context);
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
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Format user data for display
    final userName = widget.bookingData['user_name'] ?? 'Unknown User';
    final location = widget.bookingData['dropoff_point_name'] ?? 'Unknown';
    
    final dateValue = widget.bookingData['date'];
    final timeValue = widget.bookingData['time'];
    
    String date = 'N/A';
    String time = 'N/A';
    
    if (dateValue != null) {
      if (dateValue is Timestamp) {
        final dateTime = dateValue.toDate();
        date = '${dateTime.day} ${_getMonthName(dateTime.month)} ${dateTime.year}';
      } else {
        date = dateValue.toString();
      }
    }
    
    if (timeValue != null) {
      if (timeValue is Timestamp) {
        final dateTime = timeValue.toDate();
        final hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
        final period = dateTime.hour >= 12 ? 'PM' : 'AM';
        time = '$hour:${dateTime.minute.toString().padLeft(2, '0')} $period';
      } else {
        time = timeValue.toString();
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              color: Colors.white,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const Spacer(),
                  // UNITEN Logo
                  Image.asset(
                    'assets/images/uniten_logo.png',
                    height: 30,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(height: 30);
                    },
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'UniCycle',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A5C3A),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // UniCycle Icon
                  Image.asset(
                    'assets/images/unicycle_icon.png',
                    height: 30,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(height: 30);
                    },
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),

          // Content
          Expanded(
            child: Container(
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Title
                      const Text(
                        'Confirmation Pickup',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Info Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D6B42),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow('Name:', userName),
                            const SizedBox(height: 8),
                            _buildInfoRow('Location:', location),
                            const SizedBox(height: 8),
                            _buildInfoRow('Time:', time),
                            const SizedBox(height: 8),
                            _buildInfoRow('Date:', date),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Weight Input Form
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildWeightInput('Plastic', _plasticController),
                            const SizedBox(height: 16),
                            _buildWeightInput('Paper', _paperController),
                            const SizedBox(height: 16),
                            _buildWeightInput('Metal', _metalController),
                            const SizedBox(height: 16),
                            _buildWeightInput('Electronic', _electronicController),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Confirm Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _confirmPickup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2ECC71),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Confirm Pickup',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeightInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: '0.0 kg',
            hintStyle: TextStyle(color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return null;
            if (double.tryParse(v) == null) {
              return 'Please enter a valid number';
            }
            return null;
          },
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}