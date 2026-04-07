import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/shop_service.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';

class SalesConfigScreen extends StatefulWidget {
  const SalesConfigScreen({super.key});

  @override
  State<SalesConfigScreen> createState() => _SalesConfigScreenState();
}

class _SalesConfigScreenState extends State<SalesConfigScreen> {
  final List<String> _currencies = ['₭', '฿', '\$'];

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopService>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ຕັ້ງຄ່າການຂາຍ', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Currency Selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.payments_outlined, color: AppTheme.primary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ສະກຸນເງິນ', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                          Text('ກຳນົດສະກຸນເງິນຫຼັກສຳລັບລາຄາຂາຍ', style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  children: _currencies.map((currency) {
                    final isSelected = shop.currency == currency;
                    return ChoiceChip(
                      label: Text(currency, style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      )),
                      selected: isSelected,
                      selectedColor: AppTheme.primary,
                      backgroundColor: AppTheme.bgDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (selected) {
                        if (selected) {
                          shop.updateConfig(currency: currency);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('ປ່ຽນສະກຸນເງິນເປັນ $currency ແລ້ວ', style: GoogleFonts.poppins()),
                            backgroundColor: AppTheme.success,
                            duration: const Duration(seconds: 1),
                          ));
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Sound System
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.volume_up_outlined, color: AppTheme.accent),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ສຽງແຈ້ງເຕືອນ', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                      Text('ມີສຽງເຕືອນເມື່ອກົດເພີ່ມສິນຄ້າລົງກະຕ່າ', style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Switch(
                  value: shop.beepSound,
                  activeColor: AppTheme.accent,
                  onChanged: (val) {
                    shop.updateConfig(beepSound: val);
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          Text(
            'ໝາຍເຫດ: ການປ່ຽນສະກຸນເງິນອາດຈະຕ້ອງປິດ-ເປີດແອັບໃໝ່ຈິ່ງຈະມີຜົນໃນບາງໜ້າຈໍ.',
            style: GoogleFonts.poppins(color: AppTheme.warning, fontSize: 12, fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
