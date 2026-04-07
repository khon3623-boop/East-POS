import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sellappp/models/sale_model.dart';

enum SalesExportFormat { excel, pdf }

class SalesExportResult {
  final String filePath;
  final SalesExportFormat format;
  final int count;

  const SalesExportResult({
    required this.filePath,
    required this.format,
    required this.count,
  });
}

class SalesExportService {
  static Future<_PdfFonts> _loadPdfFonts() async {
    Future<pw.Font?> tryLoadFont(String path) async {
      try {
        final data = await rootBundle.load(path);
        return pw.Font.ttf(data);
      } catch (_) {
        return null;
      }
    }

    final notoLao = await tryLoadFont('assets/fonts/noto/NotoSansLao-Variable.ttf');
    final saysettha = await tryLoadFont('assets/fonts/SaysetthaOT.ttf');
    final saysetthaBold = await tryLoadFont('assets/fonts/SaysetthaMX.ttf');
    final leelaw = await tryLoadFont('assets/fonts/LeelawUI.ttf');
    final leelawBold = await tryLoadFont('assets/fonts/LeelawUI-Bold.ttf');
    final nirmala = await tryLoadFont('assets/fonts/Nirmala.ttf');
    final nirmalaBold = await tryLoadFont('assets/fonts/NirmalaB.ttf');

    final base = notoLao ?? saysettha ?? leelaw ?? nirmala ?? pw.Font.helvetica();
    final bold = notoLao ?? saysetthaBold ?? leelawBold ?? nirmalaBold ?? base;
    final fallback = <pw.Font>[
      if (notoLao != null) notoLao,
      if (saysettha != null) saysettha,
      if (saysetthaBold != null) saysetthaBold,
      if (leelaw != null) leelaw,
      if (leelawBold != null) leelawBold,
      if (nirmala != null) nirmala,
      if (nirmalaBold != null) nirmalaBold,
      base,
    ];

    return _PdfFonts(
      // Use Unicode Lao-capable fonts as primary for PDF text.
      base: base,
      bold: bold,
      fallback: fallback,
    );
  }

  static Future<SalesExportResult> exportSales({
    required List<SaleModel> sales,
    required SalesExportFormat format,
  }) async {
    final sortedSales = [...sales]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final bytes = switch (format) {
      SalesExportFormat.excel => _buildExcelBytes(sortedSales),
      SalesExportFormat.pdf => await _buildPdfBytes(sortedSales),
    };

    final filePath = await _saveBytesToFile(
      bytes: bytes,
      format: format,
    );

    return SalesExportResult(
      filePath: filePath,
      format: format,
      count: sortedSales.length,
    );
  }

  static Uint8List _buildExcelBytes(List<SaleModel> sales) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != 'Sales') {
      excel.delete(defaultSheet);
    }
    final sheet = excel['Sales'];

    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    final moneyFmt = NumberFormat('#,##0.00', 'en_US');

    const titleBg = '#1F4E78';
    const headerBg = '#2E75B6';
    const headerText = '#FFFFFF';
    const altRowBg = '#F5F9FF';
    const totalBg = '#D9E1F2';

    final titleStyle = CellStyle(
      bold: true,
      fontSize: 14,
      fontColorHex: headerText,
      backgroundColorHex: titleBg,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
    final subtitleStyle = CellStyle(
      bold: true,
      fontColorHex: '#1F4E78',
      horizontalAlign: HorizontalAlign.Left,
      verticalAlign: VerticalAlign.Center,
    );
    final headerStyle = CellStyle(
      bold: true,
      fontColorHex: headerText,
      backgroundColorHex: headerBg,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
    );
    final bodyStyle = CellStyle(
      verticalAlign: VerticalAlign.Top,
    );
    final itemsStyle = CellStyle(
      verticalAlign: VerticalAlign.Top,
      textWrapping: TextWrapping.WrapText,
    );
    final altBodyStyle = CellStyle(
      backgroundColorHex: altRowBg,
      verticalAlign: VerticalAlign.Top,
    );
    final altItemsStyle = CellStyle(
      backgroundColorHex: altRowBg,
      verticalAlign: VerticalAlign.Top,
      textWrapping: TextWrapping.WrapText,
    );
    final totalStyle = CellStyle(
      bold: true,
      backgroundColorHex: totalBg,
      horizontalAlign: HorizontalAlign.Right,
      verticalAlign: VerticalAlign.Center,
    );
    final totalValueStyle = CellStyle(
      bold: true,
      backgroundColorHex: totalBg,
      horizontalAlign: HorizontalAlign.Left,
      verticalAlign: VerticalAlign.Center,
    );

    // Title
    sheet.cell(CellIndex.indexByString('A1')).value =
        'ລາຍງານປະຫວັດການຂາຍ (Sales History)';
    sheet.merge(
      CellIndex.indexByString('A1'),
      CellIndex.indexByString('J1'),
    );
    sheet.cell(CellIndex.indexByString('A1')).cellStyle = titleStyle;

    // Summary
    final totalAmount =
        sales.fold<double>(0, (sum, sale) => sum + sale.totalAmount);
    sheet.cell(CellIndex.indexByString('A2')).value =
        'ວັນທີສ້າງລາຍງານ: ${dateFmt.format(DateTime.now())}';
    sheet.merge(
      CellIndex.indexByString('A2'),
      CellIndex.indexByString('F2'),
    );
    sheet.cell(CellIndex.indexByString('A2')).cellStyle = subtitleStyle;

    sheet.cell(CellIndex.indexByString('G2')).value = 'ຈຳນວນບິນ: ${sales.length}';
    sheet.merge(
      CellIndex.indexByString('G2'),
      CellIndex.indexByString('H2'),
    );
    sheet.cell(CellIndex.indexByString('G2')).cellStyle = subtitleStyle;

    sheet.cell(CellIndex.indexByString('I2')).value = 'ຍອດຂາຍລວມ';
    sheet.cell(CellIndex.indexByString('I2')).cellStyle = subtitleStyle;
    sheet.cell(CellIndex.indexByString('J2')).value = moneyFmt.format(totalAmount);
    sheet.cell(CellIndex.indexByString('J2')).cellStyle = subtitleStyle;

    // Header row
    const headerRow = 4;
    const headers = <String>[
      'ລຳດັບ',
      'ເລກບິນ',
      'ວັນທີ-ເວລາ',
      'ລາຍການສິນຄ້າ',
      'ຈຳນວນລາຍການ',
      'ຍອດລວມ',
      'ຮັບເງິນ',
      'ເງິນທອນ',
      'ການຊຳລະ',
      'ໝາຍເຫດ',
    ];
    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: headerRow),
      );
      cell.value = headers[col];
      cell.cellStyle = headerStyle;
    }

    // Data rows
    var row = headerRow + 1;
    for (int i = 0; i < sales.length; i++) {
      final sale = sales[i];
      final billId =
          sale.id.length >= 8 ? sale.id.substring(0, 8).toUpperCase() : sale.id;
      final itemsSummary = sale.items.isEmpty
          ? '-'
          : sale.items
              .map((item) {
                final lineTotal = item.unitPrice * item.qty;
                return '• ${item.productName} x${item.qty} = ${moneyFmt.format(lineTotal)}';
              })
              .join('\n');

      final rowValues = <dynamic>[
        i + 1,
        billId,
        dateFmt.format(sale.createdAt),
        itemsSummary,
        sale.items.length,
        moneyFmt.format(sale.totalAmount),
        moneyFmt.format(sale.paidAmount),
        moneyFmt.format(sale.change),
        sale.paymentMethod,
        sale.note ?? '',
      ];

      for (int col = 0; col < rowValues.length; col++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
        );
        cell.value = rowValues[col];

        final isAltRow = i.isOdd;
        cell.cellStyle = isAltRow
            ? (col == 3 ? altItemsStyle : altBodyStyle)
            : (col == 3 ? itemsStyle : bodyStyle);
      }

      row++;
    }

    // Total row
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
        'ສະຫຼຸບລວມ';
    sheet.merge(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
      CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: row),
    );
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).cellStyle =
        totalStyle;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: row)).value =
        moneyFmt.format(totalAmount);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: row)).cellStyle =
        totalValueStyle;

    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? <int>[]);
  }

  static Future<Uint8List> _buildPdfBytes(List<SaleModel> sales) async {
    final pdf = pw.Document();
    final fonts = await _loadPdfFonts();
    final baseTextStyle = pw.TextStyle(
      font: fonts.base,
      fontFallback: fonts.fallback,
      fontSize: 9,
    );
    final boldTextStyle = pw.TextStyle(
      font: fonts.bold,
      fontFallback: fonts.fallback,
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
    );
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    final moneyFmt = NumberFormat('#,##0.00', 'en_US');
    final totalAmount = sales.fold<double>(0, (sum, sale) => sum + sale.totalAmount);
    final totalPaid = sales.fold<double>(0, (sum, sale) => sum + sale.paidAmount);
    final totalChange = sales.fold<double>(0, (sum, sale) => sum + sale.change);

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: fonts.base,
          bold: fonts.bold,
          fontFallback: fonts.fallback,
        ),
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text(
            'ລາຍງານປະຫວັດການຂາຍ',
            style: pw.TextStyle(
              font: fonts.bold,
              fontFallback: fonts.fallback,
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text('ຈຳນວນບິນ: ${sales.length}', style: baseTextStyle),
          pw.Text(
            'ວັນທີສ້າງ: ${dateFmt.format(DateTime.now())}',
            style: baseTextStyle,
          ),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: const [
              'ລ/ດ',
              'ເລກບິນ',
              'ວັນທີ-ເວລາ',
              'ລາຍການສິນຄ້າ',
              'ຍອດລວມ',
              'ຮັບເງິນ',
              'ເງິນທອນ',
              'ການຊຳລະ',
            ],
            cellStyle: baseTextStyle,
            headerStyle: boldTextStyle,
            cellAlignments: const {
              0: pw.Alignment.center,
              1: pw.Alignment.center,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerLeft,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
              6: pw.Alignment.centerRight,
              7: pw.Alignment.center,
            },
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFE8EEF9),
            ),
            data: sales
                .asMap()
                .map(
                  (index, sale) {
                    final billId = sale.id.length >= 8
                        ? sale.id.substring(0, 8).toUpperCase()
                        : sale.id;
                    final itemNames = sale.items.isEmpty
                        ? '-'
                        : sale.items
                            .map((item) => '${item.productName} x${item.qty}')
                            .join('\n');
                    return MapEntry(index, [
                      '${index + 1}',
                      billId,
                      dateFmt.format(sale.createdAt),
                      itemNames,
                      moneyFmt.format(sale.totalAmount),
                      moneyFmt.format(sale.paidAmount),
                      moneyFmt.format(sale.change),
                      sale.paymentMethod,
                    ]);
                  },
                )
                .values
                .toList(),
          ),
          pw.SizedBox(height: 12),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColor.fromInt(0xFFCAD6EA)),
              color: PdfColor.fromInt(0xFFF7FAFF),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'ຍອດຂາຍລວມ: ${moneyFmt.format(totalAmount)}',
                  style: pw.TextStyle(
                    font: fonts.bold,
                    fontFallback: fonts.fallback,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'ຮັບເງິນລວມ: ${moneyFmt.format(totalPaid)}',
                  style: baseTextStyle,
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'ເງິນທອນລວມ: ${moneyFmt.format(totalChange)}',
                  style: baseTextStyle,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'ໝາຍເຫດ: ລາຍການສິນຄ້າຈະສະແດງ ຊື່ສິນຄ້າ x ຈຳນວນ ຂອງແຕ່ລະບິນ',
            style: baseTextStyle,
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<String> _saveBytesToFile({
    required Uint8List bytes,
    required SalesExportFormat format,
  }) async {
    final ext = format == SalesExportFormat.excel ? 'xlsx' : 'pdf';
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'sales_export_$stamp.$ext';

    final root = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${root.path}/exports/sales');
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final file = File('${exportDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  static Future<OpenResult> openExportedFile(String filePath) {
    return OpenFilex.open(filePath);
  }
}

class _PdfFonts {
  final pw.Font base;
  final pw.Font bold;
  final List<pw.Font> fallback;

  const _PdfFonts({
    required this.base,
    required this.bold,
    required this.fallback,
  });
}
