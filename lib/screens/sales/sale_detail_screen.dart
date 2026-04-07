import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/features/receipt/services/receipt_print_service.dart';
import 'package:sellappp/features/receipt/widgets/receipt_action_buttons.dart';
import 'package:sellappp/features/sales_edit/models/sale_edit_result.dart';
import 'package:sellappp/features/sales_edit/widgets/edit_sale_dialog.dart';
import 'package:sellappp/models/sale_item_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/services/hive_service.dart';

class SaleDetailScreen extends StatefulWidget {
  final SaleModel sale;

  const SaleDetailScreen({super.key, required this.sale});

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  final HiveService _db = HiveService();
  final NumberFormat _moneyFmt = NumberFormat('#,###', 'en_US');
  final DateFormat _dateFmt = DateFormat('dd/MM/yyyy HH:mm:ss');

  late SaleModel _sale;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _sale = widget.sale;
  }

  String _shortBillId(String id) => id.length >= 8 ? id.substring(0, 8).toUpperCase() : id;

  String _composeEditedNote({
    required String? previousNote,
    required SaleEditResult result,
  }) {
    final stamp = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());
    final base = previousNote?.trim() ?? '';
    final entry = '[EDITED $stamp]\n${result.changeSummary}';
    if (base.isEmpty) return entry;
    return '$base\n\n$entry';
  }

  Future<void> _onEditSale() async {
    final productProvider = context.read<ProductProvider>();
    if (productProvider.products.isEmpty) {
      productProvider.loadProducts();
    }

    final SaleEditResult? result = await showEditSaleDialog(
      context: context,
      sale: _sale,
      products: productProvider.products,
    );
    if (result == null || !mounted) return;

    setState(() => _isActionLoading = true);
    try {
      final updatedSale = await context.read<SaleProvider>().updateSale(
            saleId: _sale.id,
            items: result.items,
            totalAmount: result.totalAmount,
            paidAmount: result.paidAmount,
            paymentMethod: result.paymentMethod,
            note: _composeEditedNote(previousNote: _sale.note, result: result),
          );

      productProvider.loadProducts();
      if (!mounted) return;
      setState(() => _sale = updatedSale);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.deltaAmount > 0
                ? 'ແກ້ໄຂສຳເລັດ: ຕ້ອງຮັບເພີ່ມ ${AppConstants.currency} ${_moneyFmt.format(result.deltaAmount.abs())}'
                : result.deltaAmount < 0
                    ? 'ແກ້ໄຂສຳເລັດ: ຕ້ອງຄືນເງິນ ${AppConstants.currency} ${_moneyFmt.format(result.deltaAmount.abs())}'
                    : 'ແກ້ໄຂໃບບິນສຳເລັດ',
          ),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ບໍ່ສາມາດແກ້ໄຂໃບບິນໄດ້: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  Future<void> _onPrintSale() async {
    if (_isActionLoading) return;
    setState(() => _isActionLoading = true);
    try {
      // Build PDF first (fast path with cached fonts), then release loading state.
      final bytes = await ReceiptPrintService.buildSaleReceiptPdf(_sale);
      if (!mounted) return;
      setState(() => _isActionLoading = false);

      // Do not block UI until user closes native print screen.
      unawaited(
        ReceiptPrintService.printReceiptBytes(
          bytes: bytes,
          fileName: 'receipt_${_shortBillId(_sale.id)}.pdf',
        ).catchError((e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('ການພິມລົ້ມເຫຼວ: $e'),
              backgroundColor: AppTheme.danger,
            ),
          );
        }),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ການພິມລົ້ມເຫຼວ: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('🧾 ໃບບິນ', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Main receipt panel.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
                  Text(
                    'EasyPOS',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                  Text(
                    'ໃບບິນເລກ: ${_shortBillId(_sale.id)}',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  Text(
                    _dateFmt.format(_sale.createdAt),
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: AppTheme.divider),
                  const SizedBox(height: 8),
                  ..._sale.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: _itemImage(item),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(item.productName, style: GoogleFonts.poppins(fontSize: 13)),
                          ),
                          Text(
                            'x${item.qty}',
                            style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
                          ),
                          const SizedBox(width: 12),
                                  Text(
                                    '${AppConstants.currency} ${_moneyFmt.format(item.subtotal)}',
                                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Divider(color: AppTheme.divider),
                  const SizedBox(height: 8),
                  _row(
                    'ລວມ',
                    '${AppConstants.currency} ${_moneyFmt.format(_sale.totalAmount)}',
                    valueColor: AppTheme.accent,
                    bold: true,
                  ),
                  const SizedBox(height: 4),
                  _row('ຮັບ', '${AppConstants.currency} ${_moneyFmt.format(_sale.paidAmount)}'),
                  const SizedBox(height: 4),
                  _row(
                    'ທອນ',
                    '${AppConstants.currency} ${_moneyFmt.format(_sale.change)}',
                    valueColor: AppTheme.success,
                  ),
                  const SizedBox(height: 8),
                  Divider(color: AppTheme.divider),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ຊຳລະດ້ວຍ: ',
                        style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _sale.paymentMethod,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_sale.note != null && _sale.note!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard2,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '📝 ${_sale.note}',
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'ຂອບໃຈທີ່ໃຊ້ບໍລິການ 🙏',
                    style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReceiptActionButtons(
              isLoading: _isActionLoading,
              onEdit: _onEditSale,
              onPrint: _onPrintSale,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor, bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary)),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: bold ? 14 : 12,
            fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
            color: valueColor ?? AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _itemImage(SaleItemModel item) {
    String? path = item.productImagePath;
    if ((path == null || path.isEmpty) && item.productId.isNotEmpty) {
      path = _db.getProductById(item.productId)?.imagePath;
    }

    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: 28,
          height: 28,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Text(item.productEmoji, style: const TextStyle(fontSize: 18)),
        );
      }
    }

    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: Text(item.productEmoji, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
