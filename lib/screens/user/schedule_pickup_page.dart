import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/common_widgets.dart';
import 'schedule_pickup_page_widgets.dart';

class SchedulePickupPage extends StatefulWidget {
  const SchedulePickupPage({super.key});

  @override
  State<SchedulePickupPage> createState() => _SchedulePickupPageState();
}

class _SchedulePickupPageState extends State<SchedulePickupPage> {
  // ========== STATE VARIABLES (LOGIC) ==========
  final _formKey = GlobalKey<FormState>();
  
  TimeOfDay? _selectedTime;
  DateTime? _selectedDate;
  String? _selectedLocation;
  final Map<String, bool> _recycleItems = {
    'Plastic': false,
    'Paper': false,
    'Metal': false,
    'Electronic': false,
  };
  
  bool _isLoading = false;

  final List<String> _locations = [
    'Dewan Seri Sarjana',
    'Murni',
    'Amanah',
    'COE College',
    'Admin Building',
    'Library',
  ];

  // Colors for recycle items
  final Map<String, Color> _itemColors = {
    'Plastic': Colors.red,
    'Paper': Colors.orange,
    'Metal': Colors.grey,
    'Electronic': Colors.blue,
  };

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
              // Header (uses widget from schedule_pickup_page_widgets.dart)
              SchedulePickupHeader(
                onBack: () => Navigator.pop(context),
              ),
              
              // Form Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Title (uses widget from common_widgets.dart)
                      const PageTitle(title: 'Schedule Pickup'),
                      const SizedBox(height: 24),
                      
                      // Form Card (uses widget from common_widgets.dart)
                      WhiteCard(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Time Picker
                              const SectionLabel(label: 'Time'),
                              const SizedBox(height: 8),
                              TimePickerField(
                                selectedTime: _selectedTime,
                                onTap: _selectTime,
                              ),
                              const SizedBox(height: 20),

                              // Date Picker
                              const SectionLabel(label: 'Date'),
                              const SizedBox(height: 8),
                              DatePickerField(
                                selectedDate: _selectedDate,
                                onTap: _selectDate,
                              ),
                              const SizedBox(height: 20),

                              // Location Dropdown
                              const SectionLabel(label: 'Dropoff Location'),
                              const SizedBox(height: 8),
                              LocationDropdown(
                                selectedLocation: _selectedLocation,
                                locations: _locations,
                                onChanged: (value) {
                                  setState(() => _selectedLocation = value);
                                },
                              ),
                              const SizedBox(height: 20),

                              // Recycle Items
                              const SectionLabel(label: 'Items to Recycle'),
                              const SizedBox(height: 12),
                              ..._recycleItems.keys.map((item) {
                                return RecycleItemCheckbox(
                                  itemName: item,
                                  isSelected: _recycleItems[item]!,
                                  color: _itemColors[item]!,
                                  onTap: () {
                                    setState(() {
                                      _recycleItems[item] = !_recycleItems[item]!;
                                    });
                                  },
                                );
                              }),
                              const SizedBox(height: 30),

                              // Submit Button
                              ScheduleSubmitButton(
                                isLoading: _isLoading,
                                onPressed: _schedulePickup,
                              ),
                            ],
                          ),
                        ),
                      ),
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

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2ECC71),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2ECC71),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _schedulePickup() async {
    // Validation
    if (_selectedTime == null) {
      _showError('Please select a time');
      return;
    }
    if (_selectedDate == null) {
      _showError('Please select a date');
      return;
    }
    if (_selectedLocation == null) {
      _showError('Please select a location');
      return;
    }
    if (!_recycleItems.values.any((selected) => selected)) {
      _showError('Please select at least one item to recycle');
      return;
    }

    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);
    final selectedItems = _recycleItems.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    try {
      // Create booking in Firestore
      await FirebaseFirestore.instance.collection('user_bookings').add({
        'user_id': authService.currentUser!.uid,
        'date': Timestamp.fromDate(_selectedDate!),
        'time': Timestamp.fromDate(
          DateTime(
            _selectedDate!.year,
            _selectedDate!.month,
            _selectedDate!.day,
            _selectedTime!.hour,
            _selectedTime!.minute,
          ),
        ),
        'dropoff_point_name': _selectedLocation,
        'items_to_recycle': selectedItems,
        'status': 'pending',
        'booked_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text('Pickup scheduled successfully!')),
              ],
            ),
            backgroundColor: const Color(0xFF2ECC71),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Error: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE74C3C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}