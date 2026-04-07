import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:sellappp/models/sale_item_model.dart';

class PrinterService extends ChangeNotifier {
  static const String _macKey = 'easypos_printer_mac';
  static const String _nameKey = 'easypos_printer_name';
  static const String _footerKey = 'easypos_printer_footer';
  
  final SharedPreferences _prefs;
  
  PrinterService(this._prefs);
  
  static Future<PrinterService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PrinterService(prefs);
  }
  
  String get savedMac => _prefs.getString(_macKey) ?? '';
  String get savedName => _prefs.getString(_nameKey) ?? '';
  String get footerText => _prefs.getString(_footerKey) ?? 'ຂອບໃຈທີ່ໃຊ້ບໍລິການ';
  
  Future<void> savePrinter(String mac, String name) async {
    await _prefs.setString(_macKey, mac);
    await _prefs.setString(_nameKey, name);
    notifyListeners();
  }
  
  Future<void> removePrinter() async {
    await _prefs.remove(_macKey);
    await _prefs.remove(_nameKey);
    notifyListeners();
  }
  
  Future<void> saveFooter(String text) async {
    await _prefs.setString(_footerKey, text);
    notifyListeners();
  }
  
  Future<bool> connect() async {
    if (savedMac.isEmpty) return false;
    final bool result = await PrintBluetoothThermal.connect(macPrinterAddress: savedMac);
    return result;
  }
  
  Future<List<BluetoothInfo>> getPairedDevices() async {
    return await PrintBluetoothThermal.pairedBluetooths;
  }
  
  Future<bool> printTest() async {
    bool isConnected = await PrintBluetoothThermal.connectionStatus;
    if (!isConnected) {
      isConnected = await connect();
    }
    if (!isConnected) return false;
    
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];
    
    // Using standard ASCII for test print, as Lao fonts on thermal printers require image conversion usually.
    bytes += generator.text('EasyPOS Test Print', styles: const PosStyles(align: PosAlign.center, bold: true, width: PosTextSize.size2, height: PosTextSize.size2));
    bytes += generator.emptyLines(1);
    bytes += generator.text('Bluetooth Printer');
    bytes += generator.text('Connected Successfully!');
    bytes += generator.emptyLines(1);
    bytes += generator.text('--------------------------------');
    bytes += generator.emptyLines(2);
    
    await PrintBluetoothThermal.writeBytes(bytes);
    return true;
  }

  Future<bool> printReceipt(List<SaleItemModel> items, double total, double paid, double change, String paymentMethod, {String storeName = 'EasyPOS', String currency = '₭'}) async {
    bool isConnected = await PrintBluetoothThermal.connectionStatus;
    if (!isConnected) {
      isConnected = await connect();
    }
    if (!isConnected) return false;
    
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];
    
    // Using standard ASCII for test print to ensure compatibility
    bytes += generator.text(storeName, styles: const PosStyles(align: PosAlign.center, bold: true, width: PosTextSize.size2, height: PosTextSize.size2));
    bytes += generator.emptyLines(1);
    
    // Header
    bytes += generator.text('Receipt', styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text('Date: ${DateTime.now().toString().substring(0, 16)}', styles: const PosStyles(align: PosAlign.center));
    bytes += generator.emptyLines(1);
    bytes += generator.text('--------------------------------');
    
    // Items
    for (var item in items) {
      // Remove Lao characters if thermal printer doesn't support them natively, or just send english name.
      // We'll send standard string for now.
      String name = item.productName;
      bytes += generator.row([
        PosColumn(text: '$name x${item.qty}', width: 8, styles: const PosStyles(align: PosAlign.left)),
        PosColumn(text: '${item.unitPrice * item.qty}', width: 4, styles: const PosStyles(align: PosAlign.right)),
      ]);
    }
    
    bytes += generator.text('--------------------------------');
    bytes += generator.row([
      PosColumn(text: 'TOTAL', width: 6, styles: const PosStyles(bold: true)),
      PosColumn(text: '$currency $total', width: 6, styles: const PosStyles(align: PosAlign.right, bold: true)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'PAID ($paymentMethod)', width: 6),
      PosColumn(text: '$currency $paid', width: 6, styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'CHANGE', width: 6),
      PosColumn(text: '$currency $change', width: 6, styles: const PosStyles(align: PosAlign.right)),
    ]);
    
    bytes += generator.emptyLines(1);
    bytes += generator.text(footerText, styles: const PosStyles(align: PosAlign.center));
    bytes += generator.emptyLines(2);
    
    await PrintBluetoothThermal.writeBytes(bytes);
    return true;
  }
}
