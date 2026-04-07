import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:sellappp/core/app_constants.dart';

class ShopService extends ChangeNotifier {
  static const String _nameKey = 'easypos_shop_name';
  static const String _addressKey = 'easypos_shop_address';
  static const String _phoneKey = 'easypos_shop_phone';
  static const String _logoKey = 'easypos_shop_logo';
  static const String _currencyKey = 'easypos_shop_currency';
  static const String _beepKey = 'easypos_shop_beep';

  final SharedPreferences _prefs;

  ShopService(this._prefs);

  static Future<ShopService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final service = ShopService(prefs);
    AppConstants.currency = service.currency; // Sync global currency setup
    return service;
  }

  String get name => _prefs.getString(_nameKey) ?? 'EasyPOS';
  String get address => _prefs.getString(_addressKey) ?? '';
  String get phone => _prefs.getString(_phoneKey) ?? '';
  String get logoPath => _prefs.getString(_logoKey) ?? '';
  String get currency => _prefs.getString(_currencyKey) ?? '₭';
  bool get beepSound => _prefs.getBool(_beepKey) ?? true;

  Future<void> updateProfile({
    String? name,
    String? address,
    String? phone,
    String? logoPath,
  }) async {
    if (name != null) await _prefs.setString(_nameKey, name);
    if (address != null) await _prefs.setString(_addressKey, address);
    if (phone != null) await _prefs.setString(_phoneKey, phone);
    if (logoPath != null) await _prefs.setString(_logoKey, logoPath);
    notifyListeners();
  }

  Future<void> updateConfig({String? currency, bool? beepSound}) async {
    if (currency != null) {
      await _prefs.setString(_currencyKey, currency);
      AppConstants.currency = currency;
    }
    if (beepSound != null) await _prefs.setBool(_beepKey, beepSound);
    notifyListeners();
  }
}
