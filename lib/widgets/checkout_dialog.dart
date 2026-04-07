import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/providers/cart_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/services/printer_service.dart';
import 'package:sellappp/services/shop_service.dart';

void showCheckoutDialog(BuildContext context, CartProvider cart) {
  String paymentMethod = AppConstants.cashPayment;
  final paidController =
      TextEditingController(text: cart.total.toStringAsFixed(0));
  final formKey = GlobalKey<FormState>();
  String _fmt(double v) => NumberFormat('#,###', 'en_US').format(v);

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final viewInsets = MediaQuery.of(ctx).viewInsets;
      final screenHeight = MediaQuery.of(ctx).size.height;

      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: AppTheme.bgCard,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400,
            maxHeight: screenHeight * 0.94,
          ),
          child: StatefulBuilder(
            builder: (ctx, setLocalState) {
              final shopProvider = context.read<ShopService>();
              final paid =
                  double.tryParse(paidController.text.replaceAll(',', '')) ?? 0;
              final change = paid - cart.total;
              return Form(
                key: formKey,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    20,
                    20,
                    viewInsets.bottom + 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('ຊຳລະເງິນ',
                              style: GoogleFonts.poppins(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.bgDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('ຍອດທັງໝົດ',
                                style: GoogleFonts.poppins(
                                    color: AppTheme.textSecondary)),
                            Text(
                              '${shopProvider.currency} ${_fmt(cart.total)}',
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.accent),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('ວິທີຊຳລະ',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _paymentChip(
                                AppConstants.cashPayment,
                                '💵',
                                paymentMethod,
                                (v) => setLocalState(() => paymentMethod = v)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _paymentChip(
                                AppConstants.qrPayment,
                                '📱',
                                paymentMethod,
                                (v) => setLocalState(() => paymentMethod = v)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('ຮັບເງິນ',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 12)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: paidController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700, fontSize: 16),
                        onChanged: (_) => setLocalState(() {}),
                        validator: (v) {
                          final val =
                              double.tryParse(v?.replaceAll(',', '') ?? '');
                          if (val == null || val < cart.total) {
                            return 'ເງິນບໍ່ພໍ';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          prefixText: '${shopProvider.currency} ',
                          prefixStyle: GoogleFonts.poppins(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: change >= 0
                              ? AppTheme.success.withAlpha(26)
                              : AppTheme.danger.withAlpha(26),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: change >= 0
                                  ? AppTheme.success
                                  : AppTheme.danger),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('ທອນ',
                                style: GoogleFonts.poppins(
                                    color: AppTheme.textSecondary)),
                            Text(
                              '${shopProvider.currency} ${_fmt(change.clamp(0, double.infinity))}',
                              style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: change >= 0
                                      ? AppTheme.success
                                      : AppTheme.danger),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle_rounded),
                          label: Text('ຢືນຢັນການຂາຍ',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.success,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final saleProvider = ctx.read<SaleProvider>();
                            final productProvider = ctx.read<ProductProvider>();
                            final printerProvider = ctx.read<PrinterService>();
                            final shopProvider = ctx.read<ShopService>();

                            // Try to print
                            if (printerProvider.savedMac.isNotEmpty) {
                              try {
                                await printerProvider.printReceipt(
                                  cart.items.toList(), cart.total, paid, change, paymentMethod,
                                  storeName: shopProvider.name,
                                  currency: shopProvider.currency,
                                );
                              } catch (e) {
                                debugPrint('Print error: $e');
                              }
                            }

                            await saleProvider.completeSale(
                              items: cart.items.toList(),
                              totalAmount: cart.total,
                              paidAmount: paid,
                              paymentMethod: paymentMethod,
                            );
                            productProvider.loadProducts();
                            cart.clear();
                            if (ctx.mounted) {
                              Navigator.pop(ctx); // Close dialog
                            }

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '✅ ຂາຍສຳເລັດ! ທອນ: ${shopProvider.currency} ${_fmt(change.clamp(0, double.infinity))}',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  backgroundColor: AppTheme.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

Widget _paymentChip(
    String method, String emoji, String current, Function(String) onSelect) {
  final selected = current == method;
  return GestureDetector(
    onTap: () => onSelect(method),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppTheme.primary.withAlpha(64) : AppTheme.bgCard2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppTheme.primary : AppTheme.divider,
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              method,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                  color: selected ? AppTheme.primary : AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    ),
  );
}
