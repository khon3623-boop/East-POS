import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/shop_service.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/screens/settings/pin_setup_screen.dart';
import 'package:sellappp/screens/settings/pin_verify_screen.dart';
import 'package:sellappp/screens/settings/store_profile_screen.dart';
import 'package:sellappp/screens/settings/printer_settings_screen.dart';
import 'package:sellappp/screens/settings/data_management_screen.dart';
import 'package:sellappp/screens/settings/sales_config_screen.dart';
import 'package:sellappp/screens/settings/theme_settings_screen.dart';
import 'dart:io';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late PinService _pinService;

  @override
  void initState() {
    super.initState();
    _pinService = context.read<PinService>();
  }

  void _onChangePinTapped() async {
    if (_pinService.hasPin()) {
      // Verify old PIN first before allowing change
      final verified = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PinVerifyScreen(pinService: _pinService),
        ),
      );
      if (verified != true || !mounted) return;
    }
    // Navigate to setup a new PIN
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinSetupScreen(pinService: _pinService),
      ),
    );
    setState(() {}); // Refresh hasPin status
  }

  void _onRemovePinTapped() async {
    // Verify PIN before removing
    final verified = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinVerifyScreen(pinService: _pinService),
      ),
    );
    if (verified != true || !mounted) return;

    // Show confirmation
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('ລຶບ PIN', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'ທ່ານຕ້ອງການລຶບລະຫັດ PIN ອອກຈາກລະບົບ?\nໜ້າ ລາຍງານ ແລະ ປະຫວັດ ຈະບໍ່ຕ້ອງໃສ່ລະຫັດອີກ.',
          style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: Text('ລຶບ', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await _pinService.clearPin();
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('ລຶບ PIN ສຳເລັດ', style: GoogleFonts.poppins()),
        backgroundColor: AppTheme.success,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPin = _pinService.hasPin();
    final isPinEnabled = _pinService.isPinEnabled();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ─── Header banner ────────────────────────────────
        Consumer<ShopService>(
          builder: (context, shop, child) {
            return InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StoreProfileScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2B9AF0), Color(0xFF1E6FD9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.18)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2B1E88E5),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: shop.logoPath.isNotEmpty
                                ? Image.file(File(shop.logoPath), fit: BoxFit.cover)
                                : Container(
                                    color: Colors.white.withOpacity(0.2),
                                    child: const Icon(Icons.store_rounded, color: Colors.white, size: 30),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shop.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ຈັດການຂໍ້ມູນຮ້ານຂອງເຈົ້າ',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.touch_app_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'ກົດເພື່ອແກ້ໄຂໂປຣໄຟລ໌ຮ້ານ',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        // ─── Section: Store ────────────────────────────────
        _SectionHeader(title: '🏪  ຮ້ານຂອງຂ້ອຍ'),
        const SizedBox(height: 10),

        _SettingsCard(children: [
          _SettingsItem(
            icon: Icons.storefront_outlined,
            iconColor: AppTheme.primary,
            title: 'ຂໍ້ມູນຮ້ານ',
            subtitle: 'ຊື່, ທີ່ຢູ່, ເບີໂທ, ໂລໂກ້',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StoreProfileScreen()),
              );
            },
          ),
          const Divider(height: 1),
          _SettingsItem(
            icon: Icons.point_of_sale_outlined,
            iconColor: AppTheme.success,
            title: 'ຕັ້ງຄ່າການຂາຍ',
            subtitle: 'ສະກຸນເງິນ, ສຽງເຕືອນ',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SalesConfigScreen()),
              );
            },
          ),
          const Divider(height: 1),
          _SettingsItem(
            icon: Icons.palette_outlined,
            iconColor: AppTheme.primary,
            title: 'ຮູບແບບແອັບ (Theme)',
            subtitle: 'ໂໝດສະຫວ່າງ & ມືດ',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ThemeSettingsScreen()),
              );
            },
          ),
          const Divider(height: 1),
          _SettingsItem(
            icon: Icons.print_outlined,
            iconColor: AppTheme.accent,
            title: 'ເຄື່ອງພິມໃບບິນ',
            subtitle: 'ຕັ້ງຄ່າ Bluetooth ສຳລັບພິມບິນ',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrinterSettingsScreen()),
              );
            },
          ),
          const Divider(height: 1),
          _SettingsItem(
            icon: Icons.storage_rounded,
            iconColor: AppTheme.warning,
            title: 'ການຈັດການຂໍ້ມູນ',
            subtitle: 'ສຳຮອງຂໍ້ມູນ, ລ້າງຂໍ້ມູນ',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DataManagementScreen()),
              );
            },
          ),
        ]),
        const SizedBox(height: 24),

        // ─── Section: Security ─────────────────────────────
        _SectionHeader(title: '🔒  ຄວາມປອດໄພ'),
        const SizedBox(height: 10),

        _SettingsCard(children: [
          _SettingsItem(
            icon: Icons.pin_outlined,
            iconColor: AppTheme.primary,
            title: isPinEnabled ? 'ປິດການໃຊ້ງານ PIN' : (hasPin ? 'ເປີດໃຊ້ງານ PIN ກັບຄືນ' : 'ຕັ້ງລະຫັດ PIN'),
            subtitle: isPinEnabled
                ? 'ກຳລັງໃຊ້ PIN ເພື່ອປ້ອງກັນ ລາຍງານ ແລະ ປະຫວັດ'
                : 'ເປີດເພື່ອປ້ອງກັນຂໍ້ມູນລ້ຳຄ່າ',
            trailing: Switch(
              value: isPinEnabled,
              activeColor: AppTheme.primary,
              onChanged: (val) async {
                if (val) {
                  if (hasPin) {
                    await _pinService.setPinEnabled(true);
                    setState(() {});
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('ເປີດໃຊ້ງານ PIN ກັບຄືນສຳເລັດ', style: GoogleFonts.poppins()),
                        backgroundColor: AppTheme.success,
                      ));
                    }
                  } else {
                    _onChangePinTapped();
                  }
                } else {
                  // Turning off -> need to verify first
                  final verified = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PinVerifyScreen(pinService: _pinService)),
                  );
                  if (verified == true && mounted) {
                    await _pinService.setPinEnabled(false);
                    setState(() {});
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('ປິດການໃຊ້ງານ PIN ຊົ່ວຄາວແລ້ວ', style: GoogleFonts.poppins()),
                        backgroundColor: AppTheme.warning,
                      ));
                    }
                  }
                }
              },
            ),
            onTap: null, // Tap handled by switch
          ),
          if (hasPin) ...[
            const Divider(height: 1),
            _SettingsItem(
              icon: Icons.edit_outlined,
              iconColor: AppTheme.warning,
              title: 'ປ່ຽນ PIN ໃໝ່',
              subtitle: 'ຕ້ອງໃສ່ PIN ເກົ່າກ່ອນປ່ຽນ',
              onTap: _onChangePinTapped,
            ),
            const Divider(height: 1),
            _SettingsItem(
              icon: Icons.delete_forever_outlined,
              iconColor: AppTheme.danger,
              title: 'ລຶບ PIN ອອກຖາວອນ',
              subtitle: 'ລຶບລະຫັດອອກຈາກລະບົບທັງໝົດ',
              onTap: _onRemovePinTapped,
            ),
          ],
        ]),

        const SizedBox(height: 24),

        // ─── Section: About ────────────────────────────────
        _SectionHeader(title: 'ℹ️  ກ່ຽວກັບແອັບ'),
        const SizedBox(height: 10),

        _SettingsCard(children: [
          _SettingsItem(
            icon: Icons.info_outline_rounded,
            iconColor: AppTheme.primaryLight,
            title: 'EasyPOS',
            subtitle: 'Version 1.0.0 · Flutter',
            onTap: null,
          ),
          const Divider(height: 1),
          _SettingsItem(
            icon: Icons.storage_outlined,
            iconColor: AppTheme.success,
            title: 'ຂໍ້ມູນທ້ອງຖິ່ນ',
            subtitle: 'ຂໍ້ມູນທັງໝົດເກັບໄວ້ໃນເຄື່ອງ (Offline)',
            onTap: null,
          ),
        ]),

        const SizedBox(height: 40),

        // Security score chip
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isPinEnabled ? AppTheme.success.withOpacity(0.12) : AppTheme.warning.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isPinEnabled ? AppTheme.success : AppTheme.warning,
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPinEnabled ? Icons.verified_user_outlined : Icons.shield_outlined,
                  size: 18,
                  color: isPinEnabled ? AppTheme.success : AppTheme.warning,
                ),
                const SizedBox(width: 8),
                Text(
                  isPinEnabled ? 'ຄະແນນຄວາມປອດໄພ: 10/10 ✅' : 'ຄະແນນຄວາມປອດໄພ: 8.5/10 ⚠️',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPinEnabled ? AppTheme.success : AppTheme.warning,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─── Helper Widgets ────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontWeight: FontWeight.w700,
        fontSize: 13,
        color: AppTheme.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
      ),
      trailing: trailing ?? (onTap != null
          ? Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary)
          : null),
    );
  }
}
