// lib/screens/buyer/sell_item_screen.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';

class SellItemScreen extends StatefulWidget {
  const SellItemScreen({super.key});
  @override
  State<SellItemScreen> createState() => _SellItemScreenState();
}

class _SellItemScreenState extends State<SellItemScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _priceCtrl = TextEditingController();

  String? _category, _condition;
  File?      _imageFile;
  XFile?     _webImage;
  Uint8List? _webBytes;
  bool _loading = false;

  final _picker = ImagePicker();

  // Snacks removed
  static const _categories = [
    'Books', 'Notes', 'Electronics', 'Stationery',
    'Clothing', 'Accessories', 'Services'
  ];
  static const _conditions = ['New', 'Like New', 'Excellent', 'Good', 'Fair'];

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource src) async {
    try {
      final picked = await _picker.pickImage(
        source: src, maxWidth: 1200, maxHeight: 1200, imageQuality: 80);
      if (picked == null) return;
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() { _webImage = picked; _webBytes = bytes; });
      } else {
        setState(() { _imageFile = File(picked.path); });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not pick image: $e'),
          backgroundColor: AppColors.error));
      }
    }
  }

  void _showImageOptions() => showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 8),
        Container(width: 40, height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 12),
        Text('Select Image', style: AppText.semi(16)),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
          title: const Text('Camera'),
          onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); }),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
          title: const Text('Gallery'),
          onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); }),
        const SizedBox(height: 8),
      ]),
    ),
  );

  Future<String> _uploadImage() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = FirebaseStorage.instance.ref().child('products/$timestamp.jpg');
    if (kIsWeb && _webBytes != null) {
      await ref.putData(_webBytes!, SettableMetadata(contentType: 'image/jpeg'));
    } else if (_imageFile != null) {
      await ref.putFile(_imageFile!);
    }
    return ref.getDownloadURL();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AppState().currentUser;
    if (user == null) return;

    setState(() => _loading = true);
    try {
      String imageUrl = '';
      if (_imageFile != null || _webBytes != null) {
        imageUrl = await _uploadImage();
      }

      final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
      await FirebaseFirestore.instance.collection('products').add({
        'title':       _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price':       price,
        'category':    _category,
        'condition':   _condition,
        'imageUrl':    imageUrl,
        'sellerId':    user.id,
        'sellerName':  user.name,
        'status':      'pending',
        'createdAt':   DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      _showSuccess();
      _resetForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to list product: $e'),
        backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccess() => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🎉', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text('Product Listed!', style: AppText.heading(20)),
        const SizedBox(height: 8),
        Text('Your product is pending admin approval.',
          style: AppText.body(13), textAlign: TextAlign.center),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
          child: Text('OK', style: AppText.semi(14, color: AppColors.primary))),
      ],
    ),
  );

  void _resetForm() {
    _titleCtrl.clear(); _descCtrl.clear(); _priceCtrl.clear();
    setState(() {
      _category = null; _condition = null;
      _imageFile = null; _webImage = null; _webBytes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _imageFile != null || _webBytes != null;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
        title: const Text('List a Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Image Picker ──────────────────────────────────
            GestureDetector(
              onTap: _showImageOptions,
              child: Container(
                height: 180, width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hasImage ? AppColors.primary : AppColors.divider,
                    width: hasImage ? 2 : 1),
                  boxShadow: [BoxShadow(
                    color: AppColors.primary.withOpacity(0.06),
                    blurRadius: 8, offset: const Offset(0, 2))],
                ),
                clipBehavior: Clip.hardEdge,
                child: hasImage
                    ? Stack(fit: StackFit.expand, children: [
                        kIsWeb && _webBytes != null
                            ? Image.memory(_webBytes!, fit: BoxFit.cover)
                            : Image.file(_imageFile!, fit: BoxFit.cover),
                        Positioned(top: 8, right: 8,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.primary, shape: BoxShape.circle),
                            child: IconButton(
                              icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                              onPressed: _showImageOptions),
                          )),
                      ])
                    : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryLight, shape: BoxShape.circle),
                          child: const Icon(Icons.add_a_photo_outlined,
                            color: AppColors.primary, size: 32),
                        ),
                        const SizedBox(height: 10),
                        Text('Tap to add product image',
                          style: AppText.semi(14, color: AppColors.primary)),
                        Text('Camera or Gallery', style: AppText.body(12)),
                      ]),
              ),
            ),
            const SizedBox(height: 22),

            Text('Product Details', style: AppText.semi(16)),
            const SizedBox(height: 14),

            // Title
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Product Title',
                prefixIcon: Icon(Icons.title, color: AppColors.primary)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 14),

            // Category
            DropdownButtonFormField<String>(
              value: _category,
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v),
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined, color: AppColors.primary)),
              validator: (v) => v == null ? 'Select a category' : null,
            ),
            const SizedBox(height: 14),

            // Price
            TextFormField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price (₹)',
                prefixIcon: Icon(Icons.currency_rupee, color: AppColors.primary)),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Price is required';
                if (double.tryParse(v.trim()) == null) return 'Enter a valid price';
                if (double.parse(v.trim()) <= 0) return 'Price must be greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Condition
            DropdownButtonFormField<String>(
              value: _condition,
              items: _conditions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _condition = v),
              decoration: const InputDecoration(
                labelText: 'Condition',
                prefixIcon: Icon(Icons.star_outline, color: AppColors.primary)),
              validator: (v) => v == null ? 'Select condition' : null,
            ),
            const SizedBox(height: 14),

            // Description
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.description_outlined, color: AppColors.primary))),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required' : null,
            ),
            const SizedBox(height: 18),

            // Pending notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.warning.withOpacity(0.25)),
              ),
              child: Row(children: [
                const Text('⏳', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Pending Review', style: AppText.semi(13, color: AppColors.warning)),
                  Text('Your listing will go live after admin approval.',
                    style: AppText.body(11)),
                ])),
              ]),
            ),
            const SizedBox(height: 24),

            GradientButton(
              label: 'List Product',
              icon: Icons.upload,
              onPressed: _submit,
              loading: _loading,
            ),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }
}
