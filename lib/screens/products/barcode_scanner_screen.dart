import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sellappp/core/app_theme.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> with WidgetsBindingObserver {
  late final MobileScannerController controller;
  bool isScanned = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        controller.start();
      case AppLifecycleState.inactive:
        controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (isScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
      isScanned = true;
      controller.stop();
      final String code = barcodes.first.rawValue!;
      // Return the scanned code back to the caller
      Navigator.pop(context, code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('ສະແກນບາໂຄດ', style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on, color: Colors.yellow),
            onPressed: () => controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => controller.switchCamera(),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;
        final double scanAreaSize = width * 0.7; // 70% of screen width

        return Stack(
          children: [
            // Simple darkened background using 4 containers around the center box
            Column(
              children: [
                Expanded(
                  child: Container(color: Colors.black.withAlpha(150)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Container(color: Colors.black.withAlpha(150), height: scanAreaSize),
                    ),
                    Container(
                      width: scanAreaSize,
                      height: scanAreaSize,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.primary, width: 3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    Expanded(
                      child: Container(color: Colors.black.withAlpha(150), height: scanAreaSize),
                    ),
                  ],
                ),
                Expanded(
                  child: Container(color: Colors.black.withAlpha(150)),
                ),
              ],
            ),
            // Helper text
            Positioned(
              bottom: (height - scanAreaSize) / 2 - 60,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'ວາງບາໂຄດໃຫ້ຢູ່ໃຈກາງກ່ອງ',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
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
