import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sellappp/core/app_theme.dart';

class SalesDeleteActionBar extends StatelessWidget {
  final bool allSelected;
  final int selectedCount;
  final int totalCount;
  final ValueChanged<bool> onToggleAll;
  final VoidCallback onDelete;
  final VoidCallback onCancel;

  const SalesDeleteActionBar({
    super.key,
    required this.allSelected,
    required this.selectedCount,
    required this.totalCount,
    required this.onToggleAll,
    required this.onDelete,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 0, 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final infoRow = Row(
            children: [
              // ເລືອກທັງໝົດພາຍໃນໜ້າປະຫວັດຂາຍ
              Row(
                children: [
                  Checkbox(
                    value: allSelected && totalCount > 0,
                    onChanged: (v) => onToggleAll(v ?? false),
                  ),
                  Text(
                    'All ($totalCount)',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ເລືອກ: $selectedCount',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                ),
              ),
            ],
          );

          final actionRow = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: onCancel,
                child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
              ),
              const SizedBox(width: 4),
              ElevatedButton.icon(
                onPressed: selectedCount == 0 ? null : onDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.danger,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.delete_outline, size: 16),
                label: Text(
                  'ລົບ',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
              ),
            ],
          );

          return Row(
            children: [
              Expanded(child: infoRow),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: actionRow,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
