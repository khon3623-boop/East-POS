import 'package:shared_preferences/shared_preferences.dart';

class PinService {
  static const String _pinKey = 'easypos_pin_code';
  static const String _securityQuestionKey = 'easypos_pin_question';
  static const String _securityAnswerKey = 'easypos_pin_answer';
  static const String _pinEnabledKey = 'easypos_pin_enabled'; // ✅ ໃໝ່: flag ເປີດ/ປິດ

  final SharedPreferences _prefs;

  PinService(this._prefs);

  static Future<PinService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PinService(prefs);
  }

  /// ຕວດສອບວ່າມີ PIN ຕັ້ງໄວ້ (ໃນ Storage) ຫຼື ບໍ່
  bool hasPin() {
    return _prefs.getString(_pinKey) != null;
  }

  /// ຕວດສອບວ່ Progress PIN ຖືກ "ເປີດ" ໃຊ້ງານ ຢູ່ ຫຼື ບໍ່
  /// ຕ້ອງທັງ hasPin() == true ແລະ isPinEnabled() == true ຈຶ່ງຖາມ PIN
  bool isPinEnabled() {
    if (!hasPin()) return false;
    // Default = true ຖ້າ PIN ຕັ້ງຢູ່ ແຕ່ flag ຍັງບໍ່ໄດ້ຕັ້ງ
    return _prefs.getBool(_pinEnabledKey) ?? true;
  }

  /// ເປີດ/ປິດ PIN lock ໂດຍ**ບໍ່ລຶບ PIN** — ຮັກສາໄວ້ໃຫ້ໃຊ້ຄືນ
  Future<void> setPinEnabled(bool enabled) async {
    await _prefs.setBool(_pinEnabledKey, enabled);
  }

  Future<void> setPin(String pin, String question, String answer) async {
    await _prefs.setString(_pinKey, pin);
    await _prefs.setString(_securityQuestionKey, question);
    await _prefs.setString(_securityAnswerKey, answer.toLowerCase().trim());
    await _prefs.setBool(_pinEnabledKey, true); // ຕັ້ງ PIN ໃໝ່ = ເປີດ ທັນທີ
  }

  bool verifyPin(String pin) {
    return _prefs.getString(_pinKey) == pin;
  }

  String? getSecurityQuestion() {
    return _prefs.getString(_securityQuestionKey);
  }

  bool verifySecurityAnswer(String answer) {
    final savedAnswer = _prefs.getString(_securityAnswerKey);
    if (savedAnswer == null) return false;
    return savedAnswer == answer.toLowerCase().trim();
  }

  /// ລຶບ PIN ທັງໝົດ (ໃຊ້ສຳລັບ Reset ເທົ່ານັ້ນ)
  Future<void> clearPin() async {
    await _prefs.remove(_pinKey);
    await _prefs.remove(_securityQuestionKey);
    await _prefs.remove(_securityAnswerKey);
    await _prefs.remove(_pinEnabledKey);
  }
}
