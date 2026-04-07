import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/backup_service.dart';
import 'package:sellappp/services/hive_service.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/screens/settings/pin_verify_screen.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';

class DataManagementScreen extends StatefulWidget {
  const DataManagementScreen({super.key});

  @override
  State<DataManagementScreen> createState() => _DataManagementScreenState();
}

class _DataManagementScreenState extends State<DataManagementScreen> {
  bool _isLoading = false;

  void _backup() async {
    setState(() => _isLoading = true);
    final granted = await BackupService.requestStoragePermission();
    if (!granted && mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ກະລຸນາອະນຸຍາດການເຂົ້າເຖິງໄຟລ໌ກ່ອນ', style: GoogleFonts.poppins()), backgroundColor: AppTheme.danger));
      return;
    }

    final path = await BackupService.exportBackup();
    if (mounted) {
      setState(() => _isLoading = false);
      if (path.isNotEmpty) {
        showDialog(context: context, builder: (_) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          title: Text('ສຳເລັດ', style: GoogleFonts.poppins(color: AppTheme.success, fontWeight: FontWeight.bold)),
          content: Text(
            'ສຳຮອງຂໍ້ມູນສຳເລັດແລ້ວ!\n'
            'ໄຟລ໌ຖືກບັນທຶກໃນ app storage ແລ້ວ.\n'
            'ກະລຸນາກົດ "ແຊຣ໌ໄຟລ໌" ເພື່ອເກັບໄວ້ໃນ Files/Drive.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await BackupService.shareBackupFile(path);
              },
              child: Text('ແຊຣ໌ໄຟລ໌', style: GoogleFonts.poppins(color: AppTheme.accent)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('ຕົກລົງ', style: GoogleFonts.poppins(color: AppTheme.primary)),
            )
          ],
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ເກີດຂໍ້ຜິດພາດໃນການສຳຮອງ', style: GoogleFonts.poppins()), backgroundColor: AppTheme.danger));
      }
    }
  }

  void _restore() async {
    setState(() => _isLoading = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        return;
      }

      final filePath = result.files.single.path!;
      final validation = await BackupService.inspectBackupFile(filePath);
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (!validation.isValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ໄຟລ໌ backup ບໍ່ຖືກຕ້ອງ: ${validation.message}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          title: Text(
            'ຢືນຢັນການກູ້ຄືນ',
            style: GoogleFonts.poppins(
              color: AppTheme.warning,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'ພົບຂໍ້ມູນ:\n'
            '- ໝວດໝູ່: ${validation.categoriesCount}\n'
            '- ສິນຄ້າ: ${validation.productsCount}\n'
            '- ການຂາຍ: ${validation.salesCount}\n\n'
            'ການກູ້ຄືນຈະແທນທີ່ຂໍ້ມູນປັດຈຸບັນທັງໝົດ.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'ຍົກເລີກ',
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'ກູ້ຄືນທັນທີ',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
      if (!mounted) return;
      setState(() => _isLoading = true);
      final ok = await BackupService.importBackup(filePath);
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (ok) {
        context.read<CategoryProvider>().loadCategories();
        context.read<ProductProvider>().loadProducts();
        context.read<SaleProvider>().loadSales();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'ກູ້ຄືນຂໍ້ມູນສຳເລັດ' : 'ກູ້ຄືນຂໍ້ມູນບໍ່ສຳເລັດ',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: ok ? AppTheme.success : AppTheme.danger,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ເກີດຂໍ້ຜິດພາດລະຫວ່າງການ restore',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  void _clearData() async {
    final pinService = context.read<PinService>();
    if (pinService.hasPin()) {
      final verified = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PinVerifyScreen(pinService: pinService)),
      );
      if (verified != true) return;
    }

    if (mounted) {
      showDialog(context: context, builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('ແນ່ໃຈຫຼືບໍ່?', style: GoogleFonts.poppins(color: AppTheme.danger, fontWeight: FontWeight.bold)),
        content: Text('ການល້າງຂໍ້ມູນທຸກຢ່າງຈະລຶບ ສິນຄ້າ, ໝວດໝູ່, ແລະ ປະຫວັດການຂາຍທັງໝົດ ອອກຢ່າງຖາວອນ!', style: GoogleFonts.poppins(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ຍົກເລີກ', style: GoogleFonts.poppins(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              await HiveService().clearAllData();
              if (mounted) {
                setState(() => _isLoading = false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ລ້າງຂໍ້ມູນສຳເລັດ', style: GoogleFonts.poppins()), backgroundColor: AppTheme.success));
              }
            },
            child: Text('ລຶບທັງໝົດ', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ການຈັດການຂໍ້ມູນ', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildActionCard(
                  title: 'ສຳຮອງຂໍ້ມູນ (Backup)',
                  subtitle: 'ບັນທຶກສະຖານະຮ້ານປະຈຸບັນລົງເຄື່ອງ ເພື່ອກັນຂໍ້ມູນຫາຍ',
                  icon: Icons.backup_outlined,
                  color: AppTheme.primary,
                  onTap: _backup,
                ),
                const SizedBox(height: 16),
                _buildActionCard(
                  title: 'ກູ້ຄືນຂໍ້ມູນ (Restore)',
                  subtitle: 'ດຶງຂໍ້ມູນທີ່ເຄີຍສຳຮອງໄວ້ກັບຄືນມາ',
                  icon: Icons.restore_outlined,
                  color: AppTheme.warning,
                  onTap: _restore,
                ),
                const SizedBox(height: 48),
                _buildActionCard(
                  title: 'ລ້າງຂໍ້ມູນທັງໝົດ (Reset Data)',
                  subtitle: 'ລຶບສິນຄ້າ, ໝວດໝູ່, ປະຫວັດການຂາຍ ທັງໝົດ...',
                  icon: Icons.delete_forever_rounded,
                  color: AppTheme.danger,
                  onTap: _clearData,
                ),
              ],
            ),
    );
  }

  Widget _buildActionCard({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
