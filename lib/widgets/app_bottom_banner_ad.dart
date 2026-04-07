import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sellappp/services/ad_service.dart';

/// ============================================================
/// AppBottomBannerAd — ໂຄສະນາ Banner ນ້ອຍທ້າຍໜ້າ
/// ============================================================
/// - [currentIndex] : tab ທີ່ active ຢູ່ຂະນະນີ້ (ສ່ງຈາກ HomeScreen)
/// - ກົດ X → ປິດສະເພາະ tab ນັ້ນ, tab ອື່ນຄົງສະແດງ
/// - ຫຼັງ 1 ນາທີ → ກັບມາສະແດງໃໝ່ອັດຕະໂນມັດ (loop)
class AppBottomBannerAd extends StatefulWidget {
  final int currentIndex;
  const AppBottomBannerAd({super.key, required this.currentIndex});

  @override
  State<AppBottomBannerAd> createState() => _AppBottomBannerAdState();
}

class _AppBottomBannerAdState extends State<AppBottomBannerAd> {
  /// ເກັບ timer ຂອງແຕ່ລະ tab index
  final Map<int, Timer> _timers = {};
  /// ເກັບ tab ທີ່ dismiss ໄວ້
  final Set<int> _dismissedTabs = {};

  @override
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    super.dispose();
  }

  void _dismiss(int tabIndex) {
    setState(() => _dismissedTabs.add(tabIndex));

    // ຍົກເລີກ timer ເກົ່າ (ຖ້າມີ)
    _timers[tabIndex]?.cancel();

    // ຕັ້ງ timer 1 ນາທີ ກັບມາສະແດງ
    _timers[tabIndex] = Timer(const Duration(minutes: 1), () {
      if (mounted) {
        setState(() => _dismissedTabs.remove(tabIndex));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = widget.currentIndex;
    final isDismissed = _dismissedTabs.contains(tabIndex);

    if (isDismissed) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: AdService.instance,
      builder: (context, child) {
        final BannerAd? ad = AdService.instance.bottomBanner;
        final double adHeight =
            AdService.instance.bottomAdSize.height.toDouble();

        if (ad == null) {
          return SizedBox(width: double.infinity, height: adHeight);
        }

        return Stack(
          alignment: Alignment.topRight,
          children: [
            SizedBox(
              width: double.infinity,
              height: adHeight,
              child: AdWidget(ad: ad),
            ),
            // ປຸ່ມ X ທີ່ມຸມຂວາເທິງ
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => _dismiss(tabIndex),
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(160),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(6),
                    ),
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
