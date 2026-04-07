import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/features/sales_edit/models/sale_edit_result.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_item_model.dart';
import 'package:sellappp/models/sale_model.dart';

Future<SaleEditResult?> showEditSaleDialog({
  required BuildContext context,
  required SaleModel sale,
  required List<ProductModel> products,
}) {
  return showDialog<SaleEditResult>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _EditSaleDialog(sale: sale, products: products),
  );
}

class _EditSaleDialog extends StatefulWidget {
  final SaleModel sale;
  final List<ProductModel> products;

  const _EditSaleDialog({
    required this.sale,
    required this.products,
  });

  @override
  State<_EditSaleDialog> createState() => _EditSaleDialogState();
}

class _EditSaleDialogState extends State<_EditSaleDialog> {
  final NumberFormat _moneyFmt = NumberFormat('#,###', 'en_US');

  late final Map<String, ProductModel> _productMap;
  final Map<String, int> _originalQtyMap = <String, int>{};
  final List<_EditableItem> _workingItems = <_EditableItem>[];
  late String _paymentMethod;
  late final double _originalTotal;
  late final double _originalPaid;
  double _autoPaidAmount = 0;

  @override
  void initState() {
    super.initState();
    _productMap = {for (final p in widget.products) p.id: p};

    for (final item in widget.sale.items) {
      _originalQtyMap.update(
        item.productId,
        (value) => value + item.qty,
        ifAbsent: () => item.qty,
      );
      final product = _productMap[item.productId];
      _workingItems.add(
        _EditableItem(
          productId: item.productId,
          productName: item.productName,
          qty: item.qty,
          unitPrice: item.unitPrice,
          productEmoji: item.productEmoji,
          productImagePath: item.productImagePath,
          stock: product?.stock ?? 0,
        ),
      );
    }

    _paymentMethod = widget.sale.paymentMethod == AppConstants.cardPayment
        ? AppConstants.cashPayment
        : widget.sale.paymentMethod;
    _originalTotal = widget.sale.totalAmount;
    _originalPaid = widget.sale.paidAmount;
    _syncAutoPaid();
  }

  String _fmt(double value) => '${AppConstants.currency} ${_moneyFmt.format(value)}';

  int _maxQtyFor(_EditableItem item) {
    return (item.stock + (_originalQtyMap[item.productId] ?? 0)).clamp(0, 99999).toInt();
  }

  double _total() => _workingItems.fold(0, (sum, e) => sum + e.subtotal);

  double _deltaTotal() => _total() - _originalTotal;

  void _syncAutoPaid() {
    // Auto update paid amount from bill difference while editing.
    final target = _originalPaid + _deltaTotal();
    _autoPaidAmount = target < 0 ? 0 : target;
  }

  void _showMessage(String text) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openProductPicker() async {
    final selected = await showDialog<ProductModel>(
      context: context,
      builder: (pickerContext) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (sbContext, setSbState) {
            final filtered = widget.products
                .where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()))
                .toList();
            return Dialog(
              backgroundColor: AppTheme.bgCard,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: SizedBox(
                height: 480,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 8, 6),
                      child: Row(
                        children: [
                          Text(
                            'ເລືອກສິນຄ້າເພີ່ມ',
                            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(pickerContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: AppTheme.divider),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: TextField(
                        autofocus: false,
                        decoration: InputDecoration(
                          hintText: 'ຄົ້ນຫາສິນຄ້າ...',
                          hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          filled: true,
                          fillColor: AppTheme.bgDark,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppTheme.divider),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppTheme.divider),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppTheme.primary),
                          ),
                        ),
                        style: GoogleFonts.poppins(fontSize: 13),
                        onChanged: (value) => setSbState(() => searchQuery = value),
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Text(
                                'ບໍ່ພົບສິນຄ້າ',
                                style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary),
                              ),
                            )
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (_, index) {
                                final product = filtered[index];
                                return ListTile(
                                  leading: (product.imagePath != null && product.imagePath!.isNotEmpty)
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.file(
                                            File(product.imagePath!),
                                            width: 34,
                                            height: 34,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Text(product.emoji),
                                          ),
                                        )
                                      : Text(product.emoji, style: const TextStyle(fontSize: 20)),
                                  title: Text(
                                    product.name,
                                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    '${_fmt(product.price)} | ຄົງເຫຼືອ: ${product.stock}',
                                    style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary),
                                  ),
                                  onTap: () => Navigator.pop(pickerContext, product),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted || selected == null) return;

    final currentIndex = _workingItems.indexWhere((x) => x.productId == selected.id);
    if (currentIndex < 0) {
      if (selected.stock <= 0) {
        _showMessage('ສິນຄ້ານີ້ຄົງເຫຼືອ 0 ບໍ່ສາມາດເພີ່ມໄດ້');
        return;
      }
      setState(() {
        _workingItems.add(
          _EditableItem(
            productId: selected.id,
            productName: selected.name,
            qty: 1,
            unitPrice: selected.price,
            productEmoji: selected.emoji,
            productImagePath: selected.imagePath,
            stock: selected.stock,
          ),
        );
        _syncAutoPaid();
      });
      return;
    }

    final item = _workingItems[currentIndex];
    if (item.qty >= _maxQtyFor(item)) {
      _showMessage('ຈຳນວນເກີນ stock ທີ່ແກ້ໄຂໄດ້');
      return;
    }

    setState(() {
      _workingItems[currentIndex] = item.copyWith(qty: item.qty + 1);
      _syncAutoPaid();
    });
  }

  void _onSave() {
    if (_workingItems.isEmpty) {
      _showMessage('ບໍ່ສາມາດບັນທຶກໃບບິນທີ່ບໍ່ມີລາຍການ');
      return;
    }

    final total = _total();
    final delta = _deltaTotal();
    final changeSummary = _buildChangeSummary(delta);

    final normalized = _workingItems
        .map(
          (e) => SaleItemModel(
            productId: e.productId,
            productName: e.productName,
            qty: e.qty,
            unitPrice: e.unitPrice,
            productEmoji: e.productEmoji,
            productImagePath: e.productImagePath,
          ),
        )
        .toList();

    Navigator.of(context).pop(
      SaleEditResult(
        items: normalized,
        totalAmount: total,
        paidAmount: _autoPaidAmount,
        paymentMethod: _paymentMethod,
        deltaAmount: delta,
        changeSummary: changeSummary,
      ),
    );
  }

  String _buildChangeSummary(double delta) {
    final oldQtyMap = <String, int>{};
    final oldNameMap = <String, String>{};
    for (final item in widget.sale.items) {
      oldQtyMap.update(item.productId, (value) => value + item.qty,
          ifAbsent: () => item.qty);
      oldNameMap[item.productId] = item.productName;
    }

    final newQtyMap = <String, int>{};
    final newNameMap = <String, String>{};
    for (final item in _workingItems) {
      newQtyMap.update(item.productId, (value) => value + item.qty,
          ifAbsent: () => item.qty);
      newNameMap[item.productId] = item.productName;
    }

    final ids = <String>{...oldQtyMap.keys, ...newQtyMap.keys};
    final lines = <String>[];
    for (final id in ids) {
      final oldQty = oldQtyMap[id] ?? 0;
      final newQty = newQtyMap[id] ?? 0;
      if (oldQty == newQty) continue;

      final name = newNameMap[id] ?? oldNameMap[id] ?? 'ສິນຄ້າ';
      final diff = newQty - oldQty;
      final sign = diff > 0 ? '+' : '-';
      lines.add('$sign $name x${diff.abs()}');
    }

    final moneyDelta = _fmt(delta.abs());
    final moneyLine = delta > 0
        ? 'ຕ້ອງຮັບເພີ່ມ $moneyDelta'
        : delta < 0
            ? 'ຕ້ອງຄືນເງິນ $moneyDelta'
            : 'ຍອດເງິນຄົງເດີມ';

    final itemLine = lines.isEmpty ? 'ບໍ່ມີການປ່ຽນລາຍການ' : lines.join(' | ');
    return '$itemLine\n$moneyLine';
  }

  @override
  Widget build(BuildContext context) {
    final total = _total();
    final paid = _autoPaidAmount;
    final delta = _deltaTotal();
    final change = paid >= total ? (paid - total) : 0.0;

    return Dialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'ແກ້ໄຂໃບບິນ',
                  style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _workingItems.length,
                separatorBuilder: (_, __) => const Divider(height: 10),
                itemBuilder: (_, index) {
                  final item = _workingItems[index];
                  final maxQty = _maxQtyFor(item);
                  final canIncrease = item.qty < maxQty;

                  return Row(
                    children: [
                      _ItemPreview(item: item),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${_fmt(item.unitPrice)} | Max: $maxQty',
                              style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (item.qty <= 1) {
                            setState(() {
                              _workingItems.removeAt(index);
                              _syncAutoPaid();
                            });
                            return;
                          }
                          setState(() {
                            _workingItems[index] = item.copyWith(qty: item.qty - 1);
                            _syncAutoPaid();
                          });
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${item.qty}', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                      IconButton(
                        onPressed: !canIncrease
                            ? null
                            : () {
                                setState(() {
                                  _workingItems[index] = item.copyWith(qty: item.qty + 1);
                                  _syncAutoPaid();
                                });
                              },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openProductPicker,
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: Text(
                  'ເພີ່ມສິນຄ້າ',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _paymentChip(
                    AppConstants.cashPayment,
                    _paymentMethod,
                    () => setState(() => _paymentMethod = AppConstants.cashPayment),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _paymentChip(
                    AppConstants.qrPayment,
                    _paymentMethod,
                    () => setState(() => _paymentMethod = AppConstants.qrPayment),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.bgDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: _summaryRow('ຈຳນວນເງິນຮັບ', _fmt(paid)),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: delta > 0
                    ? AppTheme.warning.withAlpha(25)
                    : delta < 0
                        ? AppTheme.success.withAlpha(25)
                        : AppTheme.bgDark,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: delta > 0
                      ? AppTheme.warning
                      : delta < 0
                          ? AppTheme.success
                          : AppTheme.divider,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    delta > 0
                        ? 'ຮັບເງິນເພີ່ມ'
                        : delta < 0
                            ? 'ຄືນເງິນ'
                            : 'ຍອດເງິນຄົງເດີມ',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w300, color: AppTheme.textPrimary),
                  ),
                  Text(
                    _fmt(delta.abs()),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: delta > 0
                          ? AppTheme.warning
                          : delta < 0
                              ? AppTheme.success
                              : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.bgCard2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                children: [
                  _summaryRow('ຍອດລວມ', _fmt(total), bold: true),
                  const SizedBox(height: 4),
                  _summaryRow('ທອນ', _fmt(change), valueColor: AppTheme.success),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save_alt_rounded),
                    label: Text('ບັນທຶກ', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                    onPressed: _onSave,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget _paymentChip(String label, String selected, VoidCallback onTap) {
  final active = label == selected;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppTheme.primary.withAlpha(35) : AppTheme.bgDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: active ? AppTheme.primary : AppTheme.divider),
      ),
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppTheme.primary : AppTheme.textSecondary,
          ),
        ),
      ),
    ),
  );
}

Widget _summaryRow(
  String label,
  String value, {
  bool bold = false,
  Color? valueColor,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
      Text(
        value,
        style: GoogleFonts.poppins(
          fontSize: bold ? 15 : 12,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: valueColor ?? AppTheme.textPrimary,
        ),
      ),
    ],
  );
}

class _EditableItem {
  final String productId;
  final String productName;
  final int qty;
  final double unitPrice;
  final String productEmoji;
  final String? productImagePath;
  final int stock;

  const _EditableItem({
    required this.productId,
    required this.productName,
    required this.qty,
    required this.unitPrice,
    required this.productEmoji,
    required this.productImagePath,
    required this.stock,
  });

  double get subtotal => qty * unitPrice;

  _EditableItem copyWith({int? qty}) {
    return _EditableItem(
      productId: productId,
      productName: productName,
      qty: qty ?? this.qty,
      unitPrice: unitPrice,
      productEmoji: productEmoji,
      productImagePath: productImagePath,
      stock: stock,
    );
  }
}

class _ItemPreview extends StatelessWidget {
  final _EditableItem item;

  const _ItemPreview({required this.item});

  @override
  Widget build(BuildContext context) {
    final path = item.productImagePath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.file(
            file,
            width: 34,
            height: 34,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Text(item.productEmoji),
          ),
        );
      }
    }

    return SizedBox(
      width: 34,
      height: 34,
      child: Center(
        child: Text(item.productEmoji, style: const TextStyle(fontSize: 20)),
      ),
    );
  }
}
