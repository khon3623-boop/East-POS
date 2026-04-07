import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sellappp/core/app_theme.dart';

/// ============================================================
/// SentryTestScreen — ໜ້າທົດສອບ Sentry Error Tracking
/// ============================================================
/// ໃຊ້ເພື່ອກວດສອບວ່າ Sentry ເຮັດວຽກຖືກຕ້ອງ
/// ເຂົ້າໄດ້ຜ່ານ route: /sentry-test
class SentryTestScreen extends StatefulWidget {
  const SentryTestScreen({super.key});

  @override
  State<SentryTestScreen> createState() => _SentryTestScreenState();
}

class _SentryTestScreenState extends State<SentryTestScreen> {
  String _status = '';
  bool _isSending = false;

  Future<void> _sendTestError() async {
    setState(() {
      _isSending = true;
      _status = 'ກຳລັງສ່ງ error ໄປ Sentry...';
    });
    try {
      throw StateError('This is test exception — EasyPOS Sentry verify');
    } catch (e, stack) {
      await Sentry.captureException(e, stackTrace: stack);
      if (mounted) {
        setState(() {
          _isSending = false;
          _status = '✅ ສ່ງ error ໄປ Sentry ສຳເລັດ!\nກວດສອບໃນ Sentry dashboard ຂອງທ່ານ.';
        });
      }
    }
  }

  void _throwUnhandled() {
    throw StateError('This is test exception — Unhandled crash test');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        title: Text(
          '🛡️ Sentry Test',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ກວດສອບ Sentry Setup',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ກົດປຸ່ມດ້ານລຸ່ມເພື່ອສ່ງ error ທົດສອບໄປ Sentry '
                    'ຈາກນັ້ນກວດໃນ Sentry Dashboard ວ່າ error ເຂົ້າຫຼືບໍ່',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Handled exception test
            ElevatedButton.icon(
              onPressed: _isSending ? null : _sendTestError,
              icon: _isSending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.bug_report_rounded),
              label: Text(
                _isSending ? 'ກຳລັງສ່ງ...' : 'Verify Sentry (Handled Error)',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),

            // Unhandled exception test
            OutlinedButton.icon(
              onPressed: _throwUnhandled,
              icon: Icon(Icons.warning_amber_rounded,
                  color: AppTheme.warning),
              label: Text(
                'Throw Unhandled Exception',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, color: AppTheme.warning),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppTheme.warning),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),

            // Status display
            if (_status.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _status.startsWith('✅')
                      ? AppTheme.success.withAlpha(30)
                      : AppTheme.bgCard2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _status.startsWith('✅')
                        ? AppTheme.success
                        : AppTheme.divider,
                  ),
                ),
                child: Text(
                  _status,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: _status.startsWith('✅')
                        ? AppTheme.success
                        : AppTheme.textPrimary,
                    height: 1.6,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
