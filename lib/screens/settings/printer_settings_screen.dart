import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/services/printer_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sellappp/screens/settings/widgets/settings_back_button.dart';

class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  final _footerController = TextEditingController();
  List<BluetoothInfo> _devices = [];
  bool _isScanning = false;
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    final printer = context.read<PrinterService>();
    _footerController.text = printer.footerText;
    _requestPermissionsAndScan();
  }

  @override
  void dispose() {
    _footerController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissionsAndScan() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    if (statuses[Permission.bluetoothConnect]!.isGranted || statuses[Permission.bluetooth]!.isGranted) {
      _scanDevices();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('ກະລຸນາອະນຸຍາດສິດທີ Bluetooth ເພື່ອຄົ້ນຫາເຄື່ອງພິມ'),
          backgroundColor: AppTheme.danger,
        ));
      }
    }
  }

  Future<void> _scanDevices() async {
    setState(() {
      _isScanning = true;
      _devices = [];
    });
    try {
      final devices = await context.read<PrinterService>().getPairedDevices();
      if (mounted) {
        setState(() {
          _devices = devices;
          _isScanning = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('ເກີດຂໍ້ຜິດພາດ: $e'),
          backgroundColor: AppTheme.danger,
        ));
      }
    }
  }

  Future<void> _connectToDevice(BluetoothInfo device) async {
    setState(() => _isConnecting = true);
    
    final printer = context.read<PrinterService>();
    await printer.savePrinter(device.macAdress, device.name);
    
    final isConnected = await printer.connect();
    
    if (mounted) {
      setState(() => _isConnecting = false);
      if (isConnected) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('ເຊື່ອມຕໍ່ ${device.name} ສຳເລັດ', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.success,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('ເຊື່ອມຕໍ່ລົ້ມເຫຼວ, ກະລຸນາກວດສອບເຄື່ອງພິມ', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.danger,
        ));
      }
    }
  }

  void _saveFooter() {
    context.read<PrinterService>().saveFooter(_footerController.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('ບັນທຶກຂໍ້ຄວາມແລ້ວ', style: GoogleFonts.poppins()),
      backgroundColor: AppTheme.success,
    ));
  }

  void _printTest() async {
    final success = await context.read<PrinterService>().printTest();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? 'ສັ່ງພິມທົດສອບແລ້ວ' : 'ບໍ່ສາມາດພິມໄດ້, ກະລຸນາກວດສອບເຄື່ອງພິມ', style: GoogleFonts.poppins()),
        backgroundColor: success ? AppTheme.success : AppTheme.danger,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final printer = context.watch<PrinterService>();
    final hasPrinter = printer.savedMac.isNotEmpty;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('ຕັ້ງຄ່າເຄື່ອງພິມໃບບິນ', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
        leading: const SettingsBackButton(),
        leadingWidth: 64,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Printer Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: hasPrinter ? AppTheme.success.withOpacity(0.1) : AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: hasPrinter ? AppTheme.success : AppTheme.divider),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.print_rounded,
                    color: hasPrinter ? AppTheme.success : AppTheme.textSecondary,
                    size: 40,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasPrinter ? printer.savedName : 'ຍັງບໍ່ໄດ້ເຊື່ອມຕໍ່',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: hasPrinter ? AppTheme.success : Colors.white,
                          ),
                        ),
                        if (hasPrinter)
                          Text(
                            printer.savedMac,
                            style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  if (hasPrinter)
                    IconButton(
                      icon: Icon(Icons.delete_rounded, color: AppTheme.danger),
                      onPressed: () {
                        printer.removePrinter();
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Actions (Test Print)
            if (hasPrinter)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _printTest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.receipt_long, color: Colors.white),
                  label: Text('ທົດສອບພິມ', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            
            const SizedBox(height: 32),
            
            // Footer text settings
            Text('ຂໍ້ຄວາມທ້າຍໃບບິນ', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: TextField(
                controller: _footerController,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'ຂອບໃຈທີ່ໃຊ້ບໍລິການ...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.save_rounded, color: AppTheme.primary),
                    onPressed: _saveFooter,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Devices List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ອຸປະກອນທີ່ຈັບຄູ່ແລ້ວ (Bluetooth)', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                IconButton(
                  icon: _isScanning ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh_rounded),
                  onPressed: _isScanning ? null : _scanDevices,
                  color: AppTheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            if (_devices.isEmpty && !_isScanning)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text('ບໍ່ພົບອຸປະກອນ, ກະລຸນາຈັບຄູ່ Bluetooth ໃນຕັ້ງຄ່າໂທລະສັບກ່ອນ',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
                ),
              ),
              
            if (_isConnecting)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('ກຳລັງເຊື່ອມຕໍ່...', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
              
            if (!_isConnecting)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _devices.length,
                itemBuilder: (context, index) {
                  final d = _devices[index];
                  final isSelected = d.macAdress == printer.savedMac;
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.divider),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.print_outlined, color: AppTheme.textSecondary),
                      title: Text(d.name, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                      subtitle: Text(d.macAdress, style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 12)),
                      trailing: isSelected 
                          ? Icon(Icons.check_circle_rounded, color: AppTheme.primary)
                          : TextButton(
                              onPressed: () => _connectToDevice(d),
                              child: Text('ເຊື່ອມຕໍ່', style: GoogleFonts.poppins()),
                            ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
