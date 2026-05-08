import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'edit_voucher_widgets.dart';

class EditVoucherPage extends StatefulWidget {
  final String voucherId;

  const EditVoucherPage({
    super.key,
    required this.voucherId, required String voucherName,
  });

  @override
  State<EditVoucherPage> createState() => _EditVoucherPageState();
}

class _EditVoucherPageState extends State<EditVoucherPage> {
  // ========== STATE VARIABLES ==========
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pointsController = TextEditingController();
  final _stockController = TextEditingController();

  File? _selectedImage;
  String? _currentImageUrl;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadVoucherData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _pointsController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  // ========== LOAD VOUCHER DATA ==========

  Future<void> _loadVoucherData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('vouchers')
          .doc(widget.voucherId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _nameController.text = data['title'] ?? '';
          _descriptionController.text = data['description'] ?? '';
          _pointsController.text = (data['points_required'] ?? 0).toString();
          _stockController.text = (data['stock_quantity'] ?? 0).toString();
          _currentImageUrl = data['image_url'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading voucher: $e'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
          child: Column(
            children: [
              // Header
              EditVoucherHeader(
                onBack: () => Navigator.pop(context),
              ),

              // Content
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : SingleChildScrollView(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              const SizedBox(height: 20),

                              // Image Picker
                              VoucherImagePicker(
                                currentImageUrl: _currentImageUrl,
                                selectedImage: _selectedImage,
                                onPickImage: _pickImage,
                              ),
                              const SizedBox(height: 20),

                              // Input Fields Card
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 20),
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    // Name Field
                                    VoucherInputField(
                                      label: 'Reward Name',
                                      icon: Icons.card_giftcard,
                                      controller: _nameController,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter reward name';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 20),

                                    // Description Field
                                    VoucherInputField(
                                      label: 'Description',
                                      icon: Icons.description,
                                      controller: _descriptionController,
                                      maxLines: 3,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter description';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 20),

                                    // Points Field
                                    VoucherInputField(
                                      label: 'Points Required',
                                      icon: Icons.stars,
                                      controller: _pointsController,
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter points required';
                                        }
                                        if (int.tryParse(value) == null) {
                                          return 'Please enter a valid number';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 20),

                                    // Stock Field
                                    VoucherInputField(
                                      label: 'Stock Quantity',
                                      icon: Icons.inventory,
                                      controller: _stockController,
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter stock quantity';
                                        }
                                        if (int.tryParse(value) == null) {
                                          return 'Please enter a valid number';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Save Button
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: SaveVoucherButton(
                                  onPressed: _updateVoucher,
                                  isLoading: _isSaving,
                                ),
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

  // ========== IMAGE PICKER ==========

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ========== UPDATE VOUCHER ==========

  Future<void> _updateVoucher() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      String? imageUrl = _currentImageUrl;

      // Upload new image if selected
      if (_selectedImage != null) {
        String fileName = 'vouchers/${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageRef = FirebaseStorage.instance.ref().child(fileName);
        await storageRef.putFile(_selectedImage!);
        imageUrl = await storageRef.getDownloadURL();
      }

      // Update voucher in Firestore
      await FirebaseFirestore.instance
          .collection('vouchers')
          .doc(widget.voucherId)
          .update({
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'points_required': int.parse(_pointsController.text.trim()),
        'stock_quantity': int.parse(_stockController.text.trim()),
        'image_url': imageUrl,
        'updated_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Reward updated successfully!'),
              ],
            ),
            backgroundColor: Color(0xFF2ECC71),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating reward: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}