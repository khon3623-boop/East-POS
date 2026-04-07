import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/providers/product_provider.dart';

import 'package:sellappp/screens/products/barcode_scanner_screen.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;
  final String? initialBarcode;

  const AddEditProductScreen({super.key, this.product, this.initialBarcode});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descController;
  late final TextEditingController _costController;
  late final TextEditingController _barcodeController;

  String _selectedCategoryId = '';
  String _selectedUnit = 'ອັນ';
  String? _imagePath;

  bool _isEditing = false;

  final List<String> _units = ['ອັນ', 'ກິໂລ', 'ລິດ', 'ຊອງ', 'ກ່ອງ', 'ຖ້ວຍ', 'ຈານ', 'ໂຕ', 'ແກ້ວ'];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.product != null;
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(text: p?.price.toStringAsFixed(0) ?? '');
    _stockController = TextEditingController(text: p?.stock.toString() ?? '0');
    _descController = TextEditingController(text: p?.description ?? '');
    _costController = TextEditingController(text: p?.costPrice?.toStringAsFixed(0) ?? '');
    _barcodeController = TextEditingController(text: p?.barcode ?? widget.initialBarcode ?? '');
    _selectedCategoryId = p?.categoryId ?? '';
    _selectedUnit = p?.unit ?? 'ອັນ';
    _imagePath = p?.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    _costController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (picked != null) {
      setState(() => _imagePath = picked.path);
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'ເລືອກຮູບສິນຄ້າ',
                style: GoogleFonts.poppins(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.photo_library_rounded, color: AppTheme.primary),
                ),
                title: Text(
                  'ຄັງຮູບ (Gallery)',
                  style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  'ເລືອກຮູບຈາກໂທລະສັບ / ຄອມ',
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.camera_alt_rounded, color: AppTheme.accent),
                ),
                title: Text(
                  'ຖ່າຍຮູບ (Camera)',
                  style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  'ໃຊ້ກ້ອງຖ່າຍຮູບສິນຄ້າ',
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_imagePath != null) ...[
                const Divider(height: 8),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.danger.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.delete_rounded, color: AppTheme.danger),
                  ),
                  title: Text(
                    'ລຶບຮູບ',
                    style: GoogleFonts.poppins(color: AppTheme.danger, fontWeight: FontWeight.w500),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _imagePath = null);
                  },
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text(
          _isEditing ? '✏️ ແກ້ໄຂສິນຄ້າ' : '➕ ເພີ່ມສິນຄ້າໃໝ່',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('ຮູບສິນຄ້າ'),
                      const SizedBox(height: 8),
                      _buildImagePicker(),
                      const SizedBox(height: 20),
                      _sectionLabel('ຊື່ສິນຄ້າ *'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                            hintText: 'ເຊັ່ນ: ເຂົ້ານຽວ, ນ້ຳສົ້ມ...'),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'ກະລຸນາໃສ່ຊື່' : null,
                      ),
                      const SizedBox(height: 16),
                      _sectionLabel('ບາໂຄດສິນຄ້າ'),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _barcodeController,
                              decoration: const InputDecoration(
                                  hintText: 'ສະແກນ ຫຼື ພິມບາໂຄດ...'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.qr_code_scanner_rounded,
                                  color: Colors.white),
                              onPressed: () async {
                                final code = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const BarcodeScannerScreen(),
                                  ),
                                );
                                if (code != null && code is String) {
                                  setState(() {
                                    _barcodeController.text = code;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _sectionLabel('ໝວດໝູ່ *'),
                      const SizedBox(height: 6),
                      _buildCategoryDropdown(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel(
                                    'ລາຄາ (${AppConstants.currency}) *'),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _priceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                      prefixText:
                                          '${AppConstants.currency} '),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'ໃສ່ລາຄາ';
                                    if (double.tryParse(v) == null)
                                      return 'ຕົວເລກເທົ່ານັ້ນ';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel('ຕົ້ນທຶນ (ຖ້າມີ)'),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _costController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                      prefixText:
                                          '${AppConstants.currency} '),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel('ສ່ວນສາງ *'),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _stockController,
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'ໃສ່ຈຳນວນ';
                                    if (int.tryParse(v) == null)
                                      return 'ຕົວເລກເທົ່ານັ້ນ';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionLabel('ໜ່ວຍ'),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  value: _selectedUnit,
                                  dropdownColor: AppTheme.bgCard,
                                  style: GoogleFonts.poppins(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14),
                                  decoration: const InputDecoration(),
                                  items: _units
                                      .map((u) => DropdownMenuItem(
                                          value: u, child: Text(u)))
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _selectedUnit = v!),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _sectionLabel('ຄຳອະທິບາຍ (ຖ້າມີ)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            hintText: 'ອະທິບາຍສິນຄ້ານີ້...'),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: Icon(_isEditing
                              ? Icons.save_rounded
                              : Icons.add_rounded),
                          label: Text(
                            _isEditing ? 'ບັນທຶກ' : 'ເພີ່ມສິນຄ້າ',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _save,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
            fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
      );

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _imagePath != null ? AppTheme.primary : AppTheme.divider,
            width: _imagePath != null ? 2 : 1,
          ),
        ),
        child: _imagePath != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(
                      File(_imagePath!),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withAlpha(25),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primary.withAlpha(80),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_rounded,
                        color: AppTheme.primary,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ກົດເພື່ອເລືອກຮູບສິນຄ້າ',
                      style: GoogleFonts.poppins(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ຈາກຄັງຮູບ ຫຼື ຖ່າຍຮູບໃໝ່',
                      style: GoogleFonts.poppins(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Consumer<CategoryProvider>(
      builder: (_, catProvider, __) {
        final cats = catProvider.categories;
        if (_selectedCategoryId.isEmpty && cats.isNotEmpty) {
          _selectedCategoryId = cats.first.id;
        }
        return DropdownButtonFormField<String>(
          value: cats.any((c) => c.id == _selectedCategoryId) ? _selectedCategoryId : null,
          dropdownColor: AppTheme.bgCard,
          style:
              GoogleFonts.poppins(color: AppTheme.textPrimary, fontSize: 14),
          decoration: const InputDecoration(),
          hint: Text('ເລືອກໝວດໝູ່',
              style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
          items: cats
              .map((c) => DropdownMenuItem(
                    value: c.id,
                    child: Text('${c.icon} ${c.name}'),
                  ))
              .toList(),
          validator: (v) => v == null ? 'ເລືອກໝວດໝູ່' : null,
          onChanged: (v) => setState(() => _selectedCategoryId = v!),
        );
      },
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProductProvider>();

    if (_isEditing) {
      final updated = ProductModel(
        id: widget.product!.id,
        name: _nameController.text.trim(),
        categoryId: _selectedCategoryId,
        price: double.parse(_priceController.text),
        stock: int.parse(_stockController.text),
        unit: _selectedUnit,
        emoji: '📦',
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        costPrice: _costController.text.isEmpty ? null : double.tryParse(_costController.text),
        imagePath: _imagePath,
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
      );
      await provider.updateProduct(updated);
    } else {
      await provider.addProduct(
        name: _nameController.text.trim(),
        categoryId: _selectedCategoryId,
        price: double.parse(_priceController.text),
        stock: int.parse(_stockController.text),
        unit: _selectedUnit,
        emoji: '📦',
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        costPrice: _costController.text.isEmpty ? null : double.tryParse(_costController.text),
        imagePath: _imagePath,
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
