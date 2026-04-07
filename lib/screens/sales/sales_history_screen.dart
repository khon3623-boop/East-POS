import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/features/sales_export/services/sales_export_service.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/screens/sales/sale_detail_screen.dart';
import 'package:sellappp/screens/sales/widgets/sales_delete_action_bar.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  // ໂໝດລົບ: true = ສະແດງ checkbox ໃນບິນທຸກລາຍການ
  bool _isDeleteMode = false;
  final Set<String> _selectedSaleIds = <String>{};

  String _dateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  Map<String, List<SaleModel>> _groupByDate(List<SaleModel> sales) {
    final grouped = <String, List<SaleModel>>{};
    for (final sale in sales) {
      final key = _dateKey(sale.createdAt);
      grouped.putIfAbsent(key, () => []).add(sale);
    }

    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final key in sortedKeys) key: grouped[key]!};
  }

  String _displayDate(String key) =>
      DateFormat('dd/MM/yyyy').format(DateTime.parse(key));

  Future<void> _showExportSuccessDialog(String filePath) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('Export ສຳເລັດ', style: GoogleFonts.poppins()),
        content: Text(
          'ສ້າງໄຟລ໌ແລ້ວ:\n$filePath',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('ປິດ', style: GoogleFonts.poppins()),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final result = await SalesExportService.openExportedFile(filePath);
              if (!mounted) return;
              Navigator.pop(ctx);
              if (result.type != ResultType.done) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.danger,
                    content: Text('ເປີດຟາຍບໍ່ສຳເລັດ: ${result.message}'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.open_in_new),
            label: Text('ເປີດຟາຍ', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Future<void> _openExportSheet(BuildContext context, List<SaleModel> sales) async {
    final grouped = _groupByDate(sales);
    final dateKeys = grouped.keys.toList();

    final selectedDateKeys = <String>{...dateKeys};
    var exportAll = true;
    var format = SalesExportFormat.excel;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.85,
          child: StatefulBuilder(
            builder: (ctx, setModalState) {
              final selectedSales = exportAll
                  ? sales
                  : sales
                      .where((sale) => selectedDateKeys.contains(_dateKey(sale.createdAt)))
                      .toList();

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Export ປະຫວັດການຂາຍ',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            selected: format == SalesExportFormat.excel,
                            label: const Text('Excel'),
                            onSelected: (_) => setModalState(() {
                              format = SalesExportFormat.excel;
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            selected: format == SalesExportFormat.pdf,
                            label: const Text('PDF'),
                            onSelected: (_) => setModalState(() {
                              format = SalesExportFormat.pdf;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: exportAll,
                      title: Text('All ທັງໝົດ', style: GoogleFonts.poppins()),
                      onChanged: (value) {
                        setModalState(() {
                          exportAll = value ?? false;
                          if (exportAll) {
                            selectedDateKeys
                              ..clear()
                              ..addAll(dateKeys);
                          }
                        });
                      },
                    ),
                    Divider(color: AppTheme.divider),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'ເລືອກວັນທີບິນ',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: dateKeys.length,
                        itemBuilder: (_, i) {
                          final key = dateKeys[i];
                          final salesInDay = grouped[key] ?? const [];
                          final checked = selectedDateKeys.contains(key);
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: checked,
                            title: Text(
                              '${_displayDate(key)} (${salesInDay.length} ໃບ)',
                              style: GoogleFonts.poppins(fontSize: 13),
                            ),
                            onChanged: (value) {
                              setModalState(() {
                                if (value ?? false) {
                                  selectedDateKeys.add(key);
                                } else {
                                  selectedDateKeys.remove(key);
                                }
                                exportAll = selectedDateKeys.length == dateKeys.length;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: selectedSales.isEmpty
                            ? null
                            : () async {
                                Navigator.pop(ctx);
                                if (!mounted) return;
                                try {
                                  final result = await SalesExportService.exportSales(
                                    sales: selectedSales,
                                    format: format,
                                  );
                                  if (!mounted) return;
                                  await _showExportSuccessDialog(result.filePath);
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppTheme.danger,
                                      content: Text('Export ບໍ່ສຳເລັດ: $e'),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.file_download_outlined),
                        label: Text(
                          'Export (${selectedSales.length} ບິນ)',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _toggleDeleteMode() {
    setState(() {
      _isDeleteMode = !_isDeleteMode;
      if (!_isDeleteMode) {
        _selectedSaleIds.clear();
      }
    });
  }

  void _toggleSingleSale(String saleId, bool checked) {
    setState(() {
      if (checked) {
        _selectedSaleIds.add(saleId);
      } else {
        _selectedSaleIds.remove(saleId);
      }
    });
  }

  void _toggleSelectAll(List<SaleModel> sales, bool checked) {
    setState(() {
      if (checked) {
        _selectedSaleIds
          ..clear()
          ..addAll(sales.map((s) => s.id));
      } else {
        _selectedSaleIds.clear();
      }
    });
  }

  Future<bool> _showDeleteConfirmDialog(int count) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.danger),
            const SizedBox(width: 8),
            Text(
              'ແຈ້ງເຕືອນ',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'ທ່ານກຳລັງຈະລົບ $count ບິນ\nຂໍ້ມູນນີ້ຈະກູ້ຄືນບໍ່ໄດ້...',
          style: GoogleFonts.poppins(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            icon: const Icon(Icons.delete_forever_rounded),
            label: Text('ຢືນຢັນລົບ', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteSelectedSales(SaleProvider provider) async {
    if (_selectedSaleIds.isEmpty) return;

    final ids = _selectedSaleIds.toList();
    final confirmed = await _showDeleteConfirmDialog(ids.length);
    if (!confirmed) return;

    for (final id in ids) {
      await provider.deleteSale(id);
    }

    if (!mounted) return;
    setState(() {
      _selectedSaleIds.clear();
      _isDeleteMode = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        content: Text('ລົບແລ້ວ ${ids.length} ບິນ'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moneyFmt = NumberFormat('#,###', 'en_US');
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Consumer<SaleProvider>(
        builder: (_, provider, __) {
          final sales = provider.sales;
          final saleIdSet = sales.map((e) => e.id).toSet();
          _selectedSaleIds.removeWhere((id) => !saleIdSet.contains(id));

          final allSelected =
              sales.isNotEmpty && _selectedSaleIds.length == sales.length;

          if (sales.isEmpty) {
            return Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📋', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text('ຍັງບໍ່ມີລາຍການຂາຍ',
                            style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('ໄປຂາຍສິນຄ້າທີ່ແທັບ POS ກ່ອນ',
                            style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final grouped = _groupByDate(sales);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isDeleteMode ? null : () => _openExportSheet(context, sales),
                      icon: const Icon(Icons.ios_share_outlined, size: 18),
                      label: Text(
                        'Export',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _toggleDeleteMode,
                      style: OutlinedButton.styleFrom(
                        foregroundColor:
                            _isDeleteMode ? Colors.white : AppTheme.danger,
                        backgroundColor:
                            _isDeleteMode ? AppTheme.danger : Colors.transparent,
                        side: BorderSide(color: AppTheme.danger),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        minimumSize: const Size(0, 34),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: Text(
                        _isDeleteMode ? 'ປິດການລົບ' : 'ລົບ',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isDeleteMode)
                SalesDeleteActionBar(
                  allSelected: allSelected,
                  selectedCount: _selectedSaleIds.length,
                  totalCount: sales.length,
                  onToggleAll: (checked) => _toggleSelectAll(sales, checked),
                  onDelete: () => _deleteSelectedSales(provider),
                  onCancel: _toggleDeleteMode,
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  itemCount: grouped.keys.length,
                  itemBuilder: (_, i) {
                    final key = grouped.keys.elementAt(i);
                    final daySales = grouped[key]!;
                    final dayTotal = daySales.fold(0.0, (s, x) => s + x.totalAmount);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8, top: 4),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withAlpha(38),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: AppTheme.primary.withAlpha(102)),
                                ),
                                child: Text(_displayDate(key),
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      '${AppConstants.currency} ${moneyFmt.format(dayTotal)}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: AppTheme.success,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...daySales.map(
                          (sale) => _SaleTile(
                            sale: sale,
                            moneyFmt: moneyFmt,
                            dateFmt: dateFmt,
                            isDeleteMode: _isDeleteMode,
                            isSelected: _selectedSaleIds.contains(sale.id),
                            onSelectChanged: (checked) =>
                                _toggleSingleSale(sale.id, checked),
                            onTap: () {
                              if (_isDeleteMode) {
                                _toggleSingleSale(
                                  sale.id,
                                  !_selectedSaleIds.contains(sale.id),
                                );
                                return;
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SaleDetailScreen(sale: sale),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  final SaleModel sale;
  final NumberFormat moneyFmt;
  final DateFormat dateFmt;
  final VoidCallback onTap;
  final bool isDeleteMode;
  final bool isSelected;
  final ValueChanged<bool> onSelectChanged;

  const _SaleTile({
    required this.sale,
    required this.moneyFmt,
    required this.dateFmt,
    required this.onTap,
    required this.isDeleteMode,
    required this.isSelected,
    required this.onSelectChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isEdited = (sale.note ?? '').contains('[EDITED');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.success.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('🧾', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${sale.items.length} ລາຍການ',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      if (isEdited) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.warning.withAlpha(30),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.warning),
                          ),
                          child: Text(
                            'ແກ້ໄຂ',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.warning,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    dateFmt.format(sale.createdAt),
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 112),
                  child: Text(
                    '${AppConstants.currency} ${moneyFmt.format(sale.totalAmount)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accent),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(38),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    sale.paymentMethod,
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            if (isDeleteMode)
              Checkbox(
                value: isSelected,
                onChanged: (v) => onSelectChanged(v ?? false),
              )
            else
              Icon(
                Icons.chevron_right,
                color: AppTheme.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
