import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/providers/theme_provider.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ຮູບແບບແອັບ (Theme)', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(
              children: [
                _buildRadioTile(
                  context: context,
                  title: 'ໂໝດສະຫວ່າງ (Light Mode)',
                  subtitle: 'ຮູບແບບສີຂາວ-ຟ້າ ເໝາະສຳລັບກາງເວັນ',
                  icon: Icons.light_mode_rounded,
                  iconColor: Colors.orange,
                  value: false,
                  groupValue: themeProvider.isDarkMode,
                  onChanged: (bool? value) {
                    if (value != null) {
                      themeProvider.toggleTheme(value);
                    }
                  },
                ),
                Divider(color: AppTheme.divider, height: 1),
                _buildRadioTile(
                  context: context,
                  title: 'ໂໝດມືດ (Dark Mode)',
                  subtitle: 'ຮູບແບບສີດຳ-ຟ້າ ເໝາະສຳລັບກາງຄືນ',
                  icon: Icons.dark_mode_rounded,
                  iconColor: Colors.indigoAccent,
                  value: true,
                  groupValue: themeProvider.isDarkMode,
                  onChanged: (bool? value) {
                    if (value != null) {
                      themeProvider.toggleTheme(value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'ໝາຍເຫດ: ການປ່ຽນຮູບແບບອາດຈະໃຊ້ເວລາໜ້ອຍໜຶ່ງເພື່ອປັບປ່ຽນສີໃນທຸກໆໜ້າຈໍ.',
            style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 13, fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRadioTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool value,
    required bool groupValue,
    required ValueChanged<bool?> onChanged,
  }) {
    return RadioListTile<bool>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppTheme.primary,
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      secondary: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      subtitle: Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
    );
  }
}
