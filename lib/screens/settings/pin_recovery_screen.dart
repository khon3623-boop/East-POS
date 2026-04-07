import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/screens/settings/pin_setup_screen.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';

class PinRecoveryScreen extends StatefulWidget {
  final PinService pinService;

  const PinRecoveryScreen({super.key, required this.pinService});

  @override
  State<PinRecoveryScreen> createState() => _PinRecoveryScreenState();
}

class _PinRecoveryScreenState extends State<PinRecoveryScreen> {
  final _answerController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _verifyRecovery() async {
    if (!_formKey.currentState!.validate()) return;
    
    final answer = _answerController.text;
    if (widget.pinService.verifySecurityAnswer(answer)) {
      // Clear old PIN data
      await widget.pinService.clearPin();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('ຢືນຢັນສຳເລັດ! ກະລຸນາຕັ້ງ PIN ໃໝ່', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.success,
        ));
        
        // Push setup screen
        final result = await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PinSetupScreen(pinService: widget.pinService),
          ),
        );
        
        // If setup returns true, pass it back to the verify screen and then back to layout
        if (result == true && mounted) {
           Navigator.pop(context, true);
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('ຄຳຕອບບໍ່ຖືກຕ້ອງ!', style: GoogleFonts.poppins()),
        backgroundColor: AppTheme.danger,
      ));
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.pinService.getSecurityQuestion() ?? 'ບໍ່ມີຄຳຖາມຄວາມປອດໄພ?';

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ກູ້ຄືນລະຫັດ PIN',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
        backgroundColor: AppTheme.bgDark,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.textPrimary, size: 28),
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.help_center_rounded, size: 60, color: AppTheme.warning),
              const SizedBox(height: 24),
              Text(
                'ຕອບຄຳຖາມຄວາມປອດໄພ',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'ເພື່ອຢືນຢັນຕົວຕົນ ແລະ ຕັ້ງລະຫັດ PIN ໃໝ່',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ຄຳຖາມ:',
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      question,
                      style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              Text(
                'ຄຳຕອບຂອງທ່ານ',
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
              
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _verifyRecovery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'ຢືນຢັນ',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
