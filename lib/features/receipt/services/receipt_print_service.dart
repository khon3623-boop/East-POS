import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/models/sale_model.dart';

class ReceiptPrintService {
  static Future<_PdfFonts>? _fontsFuture;

  static String _shortBillId(String id) =>
      id.length >= 8 ? id.substring(0, 8).toUpperCase() : id;

  static Future<Uint8List> buildSaleReceiptPdf(SaleModel sale) async {
    return _buildReceiptPdf(sale);
  }

  static Future<void> printReceiptBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    // Open native print dialog and print immediately when user confirms a connected printer.
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: fileName,
    );
  }

  static Future<void> printSaleReceipt(SaleModel sale) async {
    final bytes = await buildSaleReceiptPdf(sale);
    await printReceiptBytes(
      bytes: bytes,
      fileName: 'receipt_${_shortBillId(sale.id)}.pdf',
    );
  }

  static Future<Uint8List> _buildReceiptPdf(SaleModel sale) async {
    final pdf = pw.Document();
    final fonts = await _loadPdfFontsCached();
    final moneyFmt = NumberFormat('#,###', 'en_US');
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm:ss');
    final noteData = _splitNormalAndEditedNotes(sale.note);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a6,
        theme: pw.ThemeData.withFont(
          base: fonts.base,
          bold: fonts.bold,
          fontFallback: fonts.fallback,
        ),
        build: (_) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    'EasyPOS',
                    style: pw.TextStyle(font: fonts.bold, fontSize: 18),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    'ໃບບິນ: ${_shortBillId(sale.id)}',
                    style: pw.TextStyle(font: fonts.base, fontSize: 10),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    dateFmt.format(sale.createdAt),
                    style: pw.TextStyle(font: fonts.base, fontSize: 9),
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Divider(),
                pw.SizedBox(height: 4),
                ...sale.items.map(
                  (item) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 4),
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            item.productName,
                            style: pw.TextStyle(font: fonts.base, fontSize: 10),
                          ),
                        ),
                        pw.Text('x${item.qty}',
                            style: pw.TextStyle(font: fonts.base, fontSize: 10)),
                        pw.SizedBox(width: 8),
                        pw.Text(
                          '${AppConstants.currency} ${moneyFmt.format(item.subtotal)}',
                          style: pw.TextStyle(font: fonts.bold, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.Divider(),
                _pdfSummaryRow(fonts, 'ລວມ',
                    '${AppConstants.currency} ${moneyFmt.format(sale.totalAmount)}', true),
                _pdfSummaryRow(fonts, 'ຮັບ',
                    '${AppConstants.currency} ${moneyFmt.format(sale.paidAmount)}', false),
                _pdfSummaryRow(fonts, 'ທອນ',
                    '${AppConstants.currency} ${moneyFmt.format(sale.change)}', false),
                pw.SizedBox(height: 8),
                pw.Text(
                  'ຊຳລະດ້ວຍ: ${sale.paymentMethod}',
                  style: pw.TextStyle(font: fonts.base, fontSize: 9),
                ),
                if (noteData.normalNote.isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 4),
                    child: pw.Text(
                      'ໝາຍເຫດ: ${noteData.normalNote}',
                      style: pw.TextStyle(font: fonts.base, fontSize: 9),
                    ),
                  ),
                if (noteData.editLogs.isNotEmpty) ...[
                  pw.SizedBox(height: 8),
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'ປະຫວັດການແກ້ໄຂບິນ',
                          style: pw.TextStyle(font: fonts.bold, fontSize: 9),
                        ),
                        pw.SizedBox(height: 4),
                        ...noteData.editLogs.map(
                          (log) => pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 4),
                            child: pw.Text(
                              log,
                              style: pw.TextStyle(font: fonts.base, fontSize: 8.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Text(
                    'ຂອບໃຈທີ່ໃຊ້ບໍລິການ',
                    style: pw.TextStyle(font: fonts.base, fontSize: 9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static _NoteParts _splitNormalAndEditedNotes(String? note) {
    final text = note?.trim() ?? '';
    if (text.isEmpty) {
      return const _NoteParts(normalNote: '', editLogs: <String>[]);
    }

    final editRegex =
        RegExp(r'(\[EDITED [^\]]+\][\s\S]*?)(?=(\n\n\[EDITED )|$)');
    final editLogs = editRegex
        .allMatches(text)
        .map((m) => (m.group(1) ?? '').trim())
        .where((x) => x.isNotEmpty)
        .toList();
    final normal = text.replaceAll(editRegex, '').trim();
    return _NoteParts(normalNote: normal, editLogs: editLogs);
  }

  static pw.Widget _pdfSummaryRow(
    _PdfFonts fonts,
    String label,
    String value,
    bool bold,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: fonts.base, fontSize: 10)),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: bold ? fonts.bold : fonts.base,
              fontSize: bold ? 12 : 10,
            ),
          ),
        ],
      ),
    );
  }

  static Future<_PdfFonts> _loadPdfFontsCached() {
    _fontsFuture ??= _loadPdfFonts();
    return _fontsFuture!;
  }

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

    return _PdfFonts(
      base: base,
      bold: bold,
      fallback: <pw.Font>[
        if (notoLao != null) notoLao,
        if (saysettha != null) saysettha,
        if (saysetthaBold != null) saysetthaBold,
        if (leelaw != null) leelaw,
        if (leelawBold != null) leelawBold,
        if (nirmala != null) nirmala,
        if (nirmalaBold != null) nirmalaBold,
        base,
      ],
    );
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

class _NoteParts {
  final String normalNote;
  final List<String> editLogs;

  const _NoteParts({
    required this.normalNote,
    required this.editLogs,
  });
}
