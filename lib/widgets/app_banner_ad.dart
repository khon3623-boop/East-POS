import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/ad_service.dart';

/// ============================================================
/// AppStartupAdDialog — Dialog ໂຄສະນາທີສະແດງຕອນເປີດແອັບ
/// ============================================================
/// ດຶງ BannerAd ທີ່ AdService ໂຫຼດລ່ວງໜ້າໄວ້ຕອນ Splash Screen
/// ດ່ວງທີ່ Dialog ຂຶ້ນ ໂຄສະນາຈະຖືກ render ທັນທີ ບໍ່ຕ້ອງລໍ.
class AppStartupAdDialog extends StatelessWidget {
  const AppStartupAdDialog({super.key});

  // ຕົວແປ static ເຊັກວ່າໂຄສະນາສະແດງໄປແລ້ວຫຼືຍັງ (ສະແດງຄັ້ງດຽວຕໍ່ Session)
  static bool _hasShown = false;

  /// ສະແດງ Dialog ຖ້າຍັງບໍ່ເຄີຍສະແດງໃນ Session ນີ້
  static void showIfNeeded(BuildContext context) {
    if (!_hasShown) {
      _hasShown = true;
      showDialog(
        context: context,
        barrierColor: Colors.black.withOpacity(0.85),
        barrierDismissible: false,
        builder: (_) => const AppStartupAdDialog(),
      );
    }
  }

  /// ສະແດງ Dialog ທຸກຄັ້ງ (ໃຊ້ສຳລັບທົດສອບ ຫຼື ສະແດງຊ້ຳ)
  /// return true ຖ້າຜູ້ໃຊ້ກົດປິດ (ປຸ່ມປິດ), return false/null ຖ້າປິດອັດຕະໂນມັດ (ຖ້າມີ)
  static Future<bool?> showForce(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      barrierDismissible: false,
      builder: (_) => const AppStartupAdDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ໃຊ້ AnimatedBuilder ເພື່ອໃຫ້ໜ້າຕ່າງອັບເດດທັນທີທີ່ໂຄສະນາພ້ອມ
    return AnimatedBuilder(
      animation: AdService.instance,
      builder: (context, child) {
        // ດຶງ BannerAd ທີ່ PreLoad ໄວ້ຈາກ AdService (ສຳລັບ Dialog ກາງໜ້າ)
        final BannerAd? ad = AdService.instance.interstitialBanner;
        final AdSize adSize = AdService.instance.interstitialAdSize;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: ad != null
                      ? SizedBox(
                          width: adSize.width.toDouble(),
                          height: adSize.height.toDouble(),
                          child: AdWidget(ad: ad),
                        )
                      : SizedBox(
                          width: adSize.width.toDouble(),
                          height: adSize.height.toDouble(),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.campaign_outlined,
                                    size: 56, color: AppTheme.primaryLight),
                                const SizedBox(height: 12),
                                Text(
                                  'ພື້ນທີ່ໂຄສະນາ',
                                  style: GoogleFonts.poppins(
                                    color: AppTheme.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(true),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.danger,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
