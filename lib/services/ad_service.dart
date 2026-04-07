import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// ============================================================
/// AdService — ບໍລິການ Pre-load ໂຄສະນາລ່ວງໜ້າ (Singleton)
/// ============================================================
///
/// ຫຼັກການ: ໂຫຼດໂຄສະນາລ່ວງໜ້າຕອນ Splash Screen ກຳລັງສະແດງ
/// ດ່ວງທີ່ຜູ້ໃຊ້ເຂົ້າໜ້າຫຼັກ — ໂຄສະນາຈະຖືກ render ທັນທີ ບໍ່ຕ້ອງລໍຖ້າ.
///
/// ============================================================
/// ວິທີໃຊ້:
///   1. ໃນ main() / SplashScreen.initState() :  AdService.instance.init()
///   2. ໃນ Widget ໂຄສະນາ               :  AdService.instance.getBannerAd()
/// ============================================================
class AdService extends ChangeNotifier {
  // Singleton pattern — ໃຫ້ມີແຕ່ instance ດຽວທົ່ວທັງ App
  AdService._();
  static final AdService instance = AdService._();

  // ============================================================
  // Ad Unit IDs
  // ⚠️ ໃຊ້ Test IDs ສຳລັບທົດສອບ
  //    ກ່ອນ Release ໃຫ້ປ່ຽນເປັນ ID ຈິ່ງຈາກ AdMob Console
  // ============================================================

  // Banner Ad ສຳລັບ Dialog ຕອນເປີດແອັບ (Medium Rectangle 300×250)
  // ສາມາດກຳນົດຜ່ານ --dart-define ໄດ້:
  // ADMOB_ANDROID_MREC_ID, ADMOB_IOS_MREC_ID
  static const String _androidMrecIdFromEnv =
      String.fromEnvironment('ADMOB_ANDROID_MREC_ID');
  static const String _iosMrecIdFromEnv =
      String.fromEnvironment('ADMOB_IOS_MREC_ID');

  // Banner Ad ທ້າຍໜ້າ (Standard Banner 320×50)
  // ສາມາດກຳນົດຜ່ານ --dart-define ໄດ້:
  // ADMOB_ANDROID_BANNER_ID, ADMOB_IOS_BANNER_ID
  static const String _androidBannerIdFromEnv =
      String.fromEnvironment('ADMOB_ANDROID_BANNER_ID');
  static const String _iosBannerIdFromEnv =
      String.fromEnvironment('ADMOB_IOS_BANNER_ID');

  // Google Test IDs (fallback)
  static const String _androidBannerTestId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _iosBannerTestId =
      'ca-app-pub-3940256099942544/2934735716';

  // ============================================================
  // state ພາຍໃນ
  // ============================================================
  bool _initialized = false; // ເຊັກວ່າ AdMob ຖືກ initialize ແລ້ວຫຼືຍັງ

  // Pre-loaded ads ທີ່ໂຫຼດໄວ້ລ່ວງໜ້າ
  BannerAd? _interstitialBanner; // ໂຄສະນາ Dialog ກາງໜ້າ
  BannerAd? _bottomBanner;       // ໂຄສະນາ Banner ທ້າຍໜ້າ

  bool _interstitialReady = false; // ໂຄສະນາ Dialog ພ້ອມສະແດງຫຼືຍັງ
  bool _bottomReady = false;       // ໂຄສະນາ Bottom ພ້ອມສະແດງຫຼືຍັງ

  // ============================================================
  // ກວດ Platform — ຮອງຮັບສະເພາະ Android ແລະ iOS
  // ============================================================
  bool get _isMobile {
    final p = defaultTargetPlatform;
    return p == TargetPlatform.android || p == TargetPlatform.iOS;
  }

  String get _interstitialAdId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      if (_androidMrecIdFromEnv.isNotEmpty) return _androidMrecIdFromEnv;
      return _androidBannerTestId;
    }

    if (_iosMrecIdFromEnv.isNotEmpty) return _iosMrecIdFromEnv;
    return _iosBannerTestId;
  }

  String get _bottomAdId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      if (_androidBannerIdFromEnv.isNotEmpty) return _androidBannerIdFromEnv;
      return _androidBannerTestId;
    }

    if (_iosBannerIdFromEnv.isNotEmpty) return _iosBannerIdFromEnv;
    return _iosBannerTestId;
  }

  // ============================================================
  // init() — ເອີ້ນຄັ້ງດຽວຕອນ SplashScreen ກຳລັງໂຊ
  // ============================================================
  Future<void> init() async {
    // ຖ້ານອກຈາກ Mobile ໃຫ້ຂ້າມ
    if (!_isMobile) return;

    // ຖ້າ initialize ແລ້ວ ໃຫ້ຂ້າມ (ປ້ອງກັນ init ຊໍ້າ)
    if (_initialized) return;

    // Initialize AdMob SDK
    await MobileAds.instance.initialize();
    _initialized = true;

    // ໂຫຼດທັງ 2 ທັນທີ — ໂສ້ງພ້ອມກັນ (parallel)
    loadInterstitial();
    _loadBottomBanner();

    if (!kDebugMode) {
      if ((defaultTargetPlatform == TargetPlatform.android &&
              (_androidMrecIdFromEnv.isEmpty || _androidBannerIdFromEnv.isEmpty)) ||
          (defaultTargetPlatform == TargetPlatform.iOS &&
              (_iosMrecIdFromEnv.isEmpty || _iosBannerIdFromEnv.isEmpty))) {
        debugPrint(
          '[AdService] Release build ຍັງບໍ່ໄດ້ສົ່ງ Ad Unit IDs ຜ່ານ --dart-define, '
          'ກຳລັງ fallback ໃຊ້ test IDs.',
        );
      }
    }

    debugPrint('[AdService] init complete. Loading ads in background...');
  }

  /// ໂຫຼດໂຄສະນາ Interstitial ໃໝ່ (ໃຊ້ຕອນປິດອັນເກົ່າໄປແລ້ວ)
  void loadInterstitial() {
    _interstitialReady = false;
    _interstitialBanner?.dispose();

    _interstitialBanner = BannerAd(
      adUnitId: _interstitialAdId,
      request: const AdRequest(),
      size: AdSize.mediumRectangle, // 300×250
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _interstitialReady = true;
          debugPrint('[AdService] Interstitial banner ready ✅');
          notifyListeners();
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('[AdService] Interstitial banner failed: $err');
          ad.dispose();
        },
      ),
    )..load();
  }

  // ============================================================
  // ໂຫຼດ Banner ທ້າຍໜ້າ (Standard Banner 320×50)
  // ============================================================
  void _loadBottomBanner() {
    _bottomReady = false;
    _bottomBanner?.dispose();

    _bottomBanner = BannerAd(
      adUnitId: _bottomAdId,
      request: const AdRequest(),
      size: AdSize.banner, // 320×50
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _bottomReady = true;
          debugPrint('[AdService] Bottom banner ready ✅');
          notifyListeners();
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('[AdService] Bottom banner failed: $err');
          ad.dispose();
        },
      ),
    )..load();
  }

  // ============================================================
  // Getters — Widget ໂຄສະນາຈະເອີ້ນ getter ເຫຼົ່ານີ້
  // ============================================================

  /// ໄດ້ BannerAd ຂອງ Dialog ກາງໜ້າ (ຖ້າພ້ອມ)
  BannerAd? get interstitialBanner => _interstitialReady ? _interstitialBanner : null;

  /// ໄດ້ BannerAd ຂອງ Bottom bar (ຖ້າພ້ອມ)
  BannerAd? get bottomBanner => _bottomReady ? _bottomBanner : null;

  /// ຂະໜາດຂອງ Bottom ad (ສຳລັບ SizedBox)
  AdSize get bottomAdSize => AdSize.banner;

  /// ຂະໜາດຂອງ Interstitial ad
  AdSize get interstitialAdSize => AdSize.mediumRectangle;
}
