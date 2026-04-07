import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/shop_service.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';
import 'dart:io';

class StoreProfileScreen extends StatefulWidget {
  const StoreProfileScreen({super.key});

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _logoPath = '';
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    final shop = context.read<ShopService>();
    _nameController.text = shop.name == 'EasyPOS' ? '' : shop.name;
    _phoneController.text = shop.phone;
    _addressController.text = shop.address;
    _logoPath = shop.logoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (!mounted) return;
      if (pickedFile != null) {
        setState(() => _logoPath = pickedFile.path);
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ບໍ່ສາມາດເລືອກຮູບໄດ້: ${e.message ?? e.code}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppTheme.danger,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ເກີດຂໍ້ຜິດພາດເວລາເລືອກຮູບ', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _save() async {
    final shop = context.read<ShopService>();
    final newName = _nameController.text.trim();
    await shop.updateProfile(
      name: newName.isEmpty ? 'EasyPOS' : newName,
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      logoPath: _logoPath,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('ບັນທຶກຂໍ້ມູນຮ້ານສຳເລັດ', style: GoogleFonts.poppins()),
        backgroundColor: AppTheme.success,
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ຂໍ້ມູນຮ້ານ', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeaderCard(),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.divider),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildTextField('ຊື່ຮ້ານ / ອົງກອນ', _nameController, Icons.storefront_rounded),
                  const SizedBox(height: 14),
                  _buildTextField('ເບີໂທຕິດຕໍ່', _phoneController, Icons.phone_rounded, TextInputType.phone),
                  const SizedBox(height: 14),
                  _buildTextField('ທີ່ຢູ່ (ຕົວຢ່າງ: ບ້ານ, ເມືອງ, ແຂວງ)', _addressController, Icons.location_on_outlined, TextInputType.multiline, 3),
                ],
              ),
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.check_rounded, color: Colors.white),
                label: Text(
                  'ບັນທຶກຂໍ້ມູນ',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard() {
    final displayName = _nameController.text.trim().isEmpty ? 'EasyPOS' : _nameController.text.trim();
    final displayPhone = _phoneController.text.trim().isEmpty ? 'ເພີ່ມເບີໂທຕິດຕໍ່' : _phoneController.text.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withOpacity(0.18),
            AppTheme.bgCard.withOpacity(0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 106,
                  height: 106,
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary, width: 2),
                  ),
                  child: _logoPath.isNotEmpty
                      ? ClipOval(
                          child: Image.file(
                            File(_logoPath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.storefront_rounded,
                              color: AppTheme.primary,
                              size: 44,
                            ),
                          ),
                        )
                      : Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 44),
                ),
              ),
              if (_isPickingImage)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.bgCard, width: 2),
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            displayPhone,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'ກົດທີ່ຮູບໂປຣໄຟລ໌ເພື່ອປ່ຽນໂລໂກ້',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppTheme.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, [TextInputType type = TextInputType.text, int maxLines = 1]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.bgCard2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: TextField(
            controller: controller,
            keyboardType: type,
            maxLines: maxLines,
            onChanged: (_) => setState(() {}),
            style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: maxLines > 1 ? 'ກະລຸນາໃສ່ຂໍ້ມູນ...' : null,
              hintStyle: GoogleFonts.poppins(color: AppTheme.textSecondary.withOpacity(0.7)),
              prefixIcon: maxLines == 1 ? Icon(icon, color: AppTheme.textSecondary) : Padding(padding: const EdgeInsets.only(bottom: 48), child: Icon(icon, color: AppTheme.textSecondary)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
