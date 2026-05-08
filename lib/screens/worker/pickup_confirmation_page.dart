import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/common_widgets.dart';
import 'pickup_confirmation_widgets.dart';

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
  // ========== STATE VARIABLES ==========
  final _formKey = GlobalKey<FormState>();
  final _plasticController = TextEditingController(text: '0.0');
  final _paperController = TextEditingController(text: '0.0');
  final _metalController = TextEditingController(text: '0.0');
  final _electronicController = TextEditingController(text: '0.0');
  
  bool _isLoading = false;
  double _totalWeight = 0.0;
  int _points = 0;
  
  // User data
  String _userName = 'Loading...';
  String _userEmail = 'Loading...';
  bool _isLoadingUserData = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _plasticController.dispose();
    _paperController.dispose();
    _metalController.dispose();
    _electronicController.dispose();
    super.dispose();
  }

  // Fetch user data from Firestore
  Future<void> _fetchUserData() async {
    try {
      final userId = widget.bookingData['user_id'];
      if (userId != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
        
        if (userDoc.exists) {
          final userData = userDoc.data();
          setState(() {
            _userName = userData?['name'] ?? 'Unknown User';
            _userEmail = userData?['email'] ?? 'No email';
            _isLoadingUserData = false;
          });
        } else {
          setState(() {
            _userName = 'Unknown User';
            _userEmail = 'No email';
            _isLoadingUserData = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching user data: $e');
      setState(() {
        _userName = 'Unknown User';
        _userEmail = 'No email';
        _isLoadingUserData = false;
      });
    }
  }

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3498DB), Color(0xFF2980B9), Color(0xFF1F618D)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              ConfirmationHeader(
                onBack: () => Navigator.pop(context),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        
                        // Page Title
                        const PageTitle(title: 'Pickup Confirmation'),
                        const SizedBox(height: 24),

                        // User Info Card
                        _buildUserInfoCard(),
                        const SizedBox(height: 24),

                        // Weight Input Section
                        _buildWeightInputSection(),
                        const SizedBox(height: 24),

                        // Summary Card
                        SummaryCard(
                          totalWeight: _totalWeight,
                          points: _points,
                        ),
                        const SizedBox(height: 30),

                        // Confirm Button
                        ConfirmButton(
                          onPressed: _confirmPickup,
                          isLoading: _isLoading,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========== UI BUILDING ==========

  Widget _buildUserInfoCard() {
    final items = List<String>.from(widget.bookingData['items_to_recycle'] ?? []);
    
    // Format date - SAFE handling
    String formattedDate = 'N/A';
    try {
      if (widget.bookingData['date'] != null) {
        if (widget.bookingData['date'] is Timestamp) {
          final date = (widget.bookingData['date'] as Timestamp).toDate();
          formattedDate = '${date.day}/${date.month}/${date.year}';
        } else if (widget.bookingData['date'] is String) {
          formattedDate = widget.bookingData['date'] as String;
        }
      }
    } catch (e) {
      print('Error parsing date: $e');
      formattedDate = 'N/A';
    }
    
    // Format time - SAFE handling
    String formattedTime = 'N/A';
    try {
      if (widget.bookingData['time'] != null) {
        if (widget.bookingData['time'] is Timestamp) {
          final time = (widget.bookingData['time'] as Timestamp).toDate();
          final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
          final minute = time.minute.toString().padLeft(2, '0');
          final period = time.hour >= 12 ? 'PM' : 'AM';
          formattedTime = '$hour:$minute $period';
        } else if (widget.bookingData['time'] is String) {
          formattedTime = widget.bookingData['time'] as String;
        }
      }
    } catch (e) {
      print('Error parsing time: $e');
      formattedTime = 'N/A';
    }

    return UserInfoCard(
      userName: _userName,
      userEmail: _userEmail,
      location: widget.bookingData['dropoff_point_name'] ?? 'Unknown Location',
      date: formattedDate,
      time: formattedTime,
      items: items,
    );
  }

  Widget _buildWeightInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          // Title
          const Row(
            children: [
              Icon(Icons.scale, color: Color(0xFF3498DB), size: 24),
              SizedBox(width: 12),
              Text(
                'Enter Weights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Weight inputs
          WeightInputField(
            label: 'Plastic',
            icon: Icons.recycling,
            color: Colors.red,
            controller: _plasticController,
            onChanged: (_) => _calculateTotal(),
          ),
          const SizedBox(height: 12),
          
          WeightInputField(
            label: 'Paper',
            icon: Icons.description,
            color: Colors.orange,
            controller: _paperController,
            onChanged: (_) => _calculateTotal(),
          ),
          const SizedBox(height: 12),
          
          WeightInputField(
            label: 'Metal',
            icon: Icons.hardware,
            color: Colors.grey,
            controller: _metalController,
            onChanged: (_) => _calculateTotal(),
          ),
          const SizedBox(height: 12),
          
          WeightInputField(
            label: 'Electronic',
            icon: Icons.devices,
            color: Colors.blue,
            controller: _electronicController,
            onChanged: (_) => _calculateTotal(),
          ),
        ],
      ),
    );
  }

  // ========== LOGIC ==========

  void _calculateTotal() {
    setState(() {
      final plastic = double.tryParse(_plasticController.text) ?? 0.0;
      final paper = double.tryParse(_paperController.text) ?? 0.0;
      final metal = double.tryParse(_metalController.text) ?? 0.0;
      final electronic = double.tryParse(_electronicController.text) ?? 0.0;
      
      _totalWeight = plastic + paper + metal + electronic;
      _points = (_totalWeight * 2).round(); // 2 points per kg
    });
  }

  Future<void> _confirmPickup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_totalWeight == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least one weight value'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = widget.bookingData['user_id'];
      
      // Update booking with weights as NUMBERS (not strings!)
      await FirebaseFirestore.instance
          .collection('user_bookings')
          .doc(widget.bookingId)
          .update({
        'status': 'completed',
        'completed_at': FieldValue.serverTimestamp(),
        'total_weight': _totalWeight, // ✅ Number
        'plastic_weight': double.tryParse(_plasticController.text) ?? 0.0, // ✅ Number
        'paper_weight': double.tryParse(_paperController.text) ?? 0.0, // ✅ Number
        'metal_weight': double.tryParse(_metalController.text) ?? 0.0, // ✅ Number
        'electronic_weight': double.tryParse(_electronicController.text) ?? 0.0, // ✅ Number
        'points_earned': _points,
      });

      // Award points to user
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({
        'points': FieldValue.increment(_points),
        'total_items_recycled': FieldValue.increment(1),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pickup confirmed! User earned $_points points',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF2ECC71),
            duration: const Duration(seconds: 3),
          ),
        );
        
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}