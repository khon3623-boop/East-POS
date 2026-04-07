import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';

class PinSetupScreen extends StatefulWidget {
  final PinService pinService;

  const PinSetupScreen({super.key, required this.pinService});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _enteredPin = '';
  String _confirmedPin = '';
  bool _isConfirming = false;

  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  bool _isSettingSecurity = false;

  void _onDigitPressed(String digit) {
    if (_isSettingSecurity) return;
    
    setState(() {
      if (!_isConfirming) {
        if (_enteredPin.length < 4) _enteredPin += digit;
        if (_enteredPin.length == 4) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) setState(() => _isConfirming = true);
          });
        }
      } else {
        if (_confirmedPin.length < 4) _confirmedPin += digit;
        if (_confirmedPin.length == 4) {
          if (_enteredPin == _confirmedPin) {
            // PIN match, proceed to security question
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) setState(() => _isSettingSecurity = true);
            });
          } else {
            // Mismatch
            _showError('ລະຫັດ PIN ບໍ່ກົງກັນ ກະລຸນາລອງໃໝ່');
            setState(() {
              _enteredPin = '';
              _confirmedPin = '';
              _isConfirming = false;
            });
          }
        }
      }
    });
  }

  void _onBackspacePressed() {
    if (_isSettingSecurity) return;

    setState(() {
      if (!_isConfirming && _enteredPin.isNotEmpty) {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      } else if (_isConfirming && _confirmedPin.isNotEmpty) {
        _confirmedPin = _confirmedPin.substring(0, _confirmedPin.length - 1);
      }
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.poppins()),
      backgroundColor: AppTheme.danger,
    ));
  }

  Future<void> _savePinAndSecurity() async {
    if (!_formKey.currentState!.validate()) return;
    
    final question = _questionController.text.trim();
    final answer = _answerController.text.trim();
    
    await widget.pinService.setPin(_confirmedPin, question, answer);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('ຕັ້ງຄ່າຄວາມປອດໄພສຳເລັດແລ້ວ!', style: GoogleFonts.poppins()),
        backgroundColor: AppTheme.success,
      ));
      // Return true to indicate success
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text(
          'ຕັ້ງລະຫັດ PIN (4 ຕົວ)',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.bgDark,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.textPrimary, size: 28),
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isSettingSecurity ? _buildSecuritySetup() : _buildPinSetup(),
        ),
      ),
    );
  }

  Widget _buildPinSetup() {
    final currentInput = _isConfirming ? _confirmedPin : _enteredPin;

    return Column(
      key: const ValueKey('pin_setup'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Icon(Icons.lock_outline_rounded, size: 60, color: AppTheme.primary),
        const SizedBox(height: 24),
        Text(
          _isConfirming
              ? 'ຍືນຍັນລະຫັດ PIN ອີກຄັ້ງ'
              : 'ຕັ້ງລະຫັດ PIN ເພື່ອປົກປ້ອງຂໍ້ມູນການຂາຍ',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        // Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final isFilled = index < currentInput.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFilled ? AppTheme.primary : AppTheme.bgCard,
                border: Border.all(
                  color: isFilled ? AppTheme.primary : AppTheme.divider,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const Spacer(),
        // Keypad
        _NumericKeypad(
          onDigit: _onDigitPressed,
          onBackspace: _onBackspacePressed,
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSecuritySetup() {
    return SingleChildScrollView(
      key: const ValueKey('security_setup'),
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.shield_rounded, size: 60, color: AppTheme.success),
            const SizedBox(height: 16),
            Text(
              'ຕັ້ງຄຳຖາມຄວາມປອດໄພ',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'ໃຊ້ສຳລັບກູ້ຄືນລະຫັດໃນກໍລະນີລືມລະຫັດ PIN',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            Text(
              'ຄຳຖາມ (ຕົວຢ່າງ: ສັດລ້ຽງໂຕທຳອິດຊື່ຫຍັງ?)',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _questionController,
              decoration: InputDecoration(
                hintText: 'ປ້ອນຄຳຖາມ...',
                filled: true,
                fillColor: AppTheme.bgCard,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'ກະລຸນາປ້ອນຄຳຖາມ' : null,
            ),
            const SizedBox(height: 20),
            
            Text(
              'ຄຳຕອບ',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _answerController,
              decoration: InputDecoration(
                hintText: 'ປ້ອນຄຳຕອບ...',
                filled: true,
                fillColor: AppTheme.bgCard,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'ກະລຸນາປ້ອນຄຳຕອບ' : null,
            ),
            
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _savePinAndSecurity,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'ບັນທຶກ ແລະ ເປີດໃຊ້ງານ PIN',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  const _NumericKeypad({required this.onDigit, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildKey('1'),
              _buildKey('2'),
              _buildKey('3'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildKey('4'),
              _buildKey('5'),
              _buildKey('6'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildKey('7'),
              _buildKey('8'),
              _buildKey('9'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 70), // Placeholder
              _buildKey('0'),
              SizedBox(
                width: 70,
                height: 70,
                child: IconButton(
                  onPressed: onBackspace,
                  icon: const Icon(Icons.backspace_outlined, size: 28),
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String digit) {
    return InkWell(
      onTap: () => onDigit(digit),
      borderRadius: BorderRadius.circular(35),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.bgCard,
          border: Border.all(color: AppTheme.divider),
        ),
        alignment: Alignment.center,
        child: Text(
          digit,
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}
