import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/screens/settings/pin_recovery_screen.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';

class PinVerifyScreen extends StatefulWidget {
  final PinService pinService;

  const PinVerifyScreen({super.key, required this.pinService});

  @override
  State<PinVerifyScreen> createState() => _PinVerifyScreenState();
}

class _PinVerifyScreenState extends State<PinVerifyScreen>
    with SingleTickerProviderStateMixin {
  String _enteredPin = '';
  bool _hasError = false;

  // For shaking an incorrect PIN
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigitPressed(String digit) {
    if (_enteredPin.length >= 4) return;
    
    setState(() {
      _hasError = false;
      _enteredPin += digit;
      
      if (_enteredPin.length == 4) {
        _verifyPin();
      }
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (_enteredPin.isNotEmpty) {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _hasError = false;
      }
    });
  }

  void _verifyPin() async {
    // slight delay to show the 4th dot filled
    await Future.delayed(const Duration(milliseconds: 200));

    if (widget.pinService.verifyPin(_enteredPin)) {
      if (mounted) Navigator.pop(context, true);
    } else {
      if (mounted) {
        setState(() {
          _hasError = true;
          _enteredPin = '';
        });
        _shakeController.forward(from: 0.0);
      }
    }
  }

  void _onForgotPin() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinRecoveryScreen(pinService: widget.pinService),
      ),
    );

    if (result == true && mounted) {
      // PIN was reset and user set a new one, or PIN was cleared.
      // We return true so layout knows PIN check passed / is no longer needed
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ຢືນຢັນຕົວຕົນ',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
        centerTitle: true,
        backgroundColor: AppTheme.bgDark,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.textPrimary, size: 28),
        leading: SettingsBackButton(
          onPressed: () => Navigator.pop(context, false),
        ),
        leadingWidth: 64,
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(Icons.lock_rounded, size: 60, color: AppTheme.primary),
            const SizedBox(height: 24),
            Text(
              'ກະລຸນາປ້ອນລະຫັດ PIN',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 32),
            
            // Dots with Shake Animation
            AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final offset = _hasError
                    ? sin(_shakeController.value * pi * 3) * 12
                    : 0.0;
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      final isFilled = index < _enteredPin.length;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _hasError
                              ? AppTheme.danger
                              : isFilled
                                  ? AppTheme.primary
                                  : AppTheme.bgCard,
                          border: Border.all(
                            color: _hasError
                                ? AppTheme.danger
                                : isFilled
                                    ? AppTheme.primary
                                    : AppTheme.divider,
                            width: 2,
                          ),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            if (_hasError)
              Text(
                'ລະຫັດ PIN ບໍ່ຖືກຕ້ອງ!',
                style: GoogleFonts.poppins(color: AppTheme.danger, fontSize: 13),
              )
            else
              const SizedBox(height: 19), // placeholder for error text height
              
            const Spacer(),
            
            // Keypad
            _NumericKeypad(
              onDigit: _onDigitPressed,
              onBackspace: _onBackspacePressed,
            ),
            const SizedBox(height: 20),
            
            TextButton(
              onPressed: _onForgotPin,
              child: Text(
                'ລືມລະຫັດ PIN?',
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// Reuse from pin_setup_screen.dart (in a real app, move to a shared widget file, but since this is small we duplicate for simplicity)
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
              _buildKey('1'), _buildKey('2'), _buildKey('3'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildKey('4'), _buildKey('5'), _buildKey('6'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildKey('7'), _buildKey('8'), _buildKey('9'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 70),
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
        width: 70, height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.bgCard,
          border: Border.all(color: AppTheme.divider),
        ),
        alignment: Alignment.center,
        child: Text(
          digit,
          style: GoogleFonts.poppins(
            fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}
