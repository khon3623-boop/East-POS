import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/models/category_model.dart';
import 'package:sellappp/providers/category_provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Consumer<CategoryProvider>(
        builder: (_, provider, __) {
          final cats = provider.categories;
          if (cats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🗂️', style: TextStyle(fontSize: 48)),
                  Text('ບໍ່ມີໝວດໝູ່',
                      style: GoogleFonts.poppins(
                          color: AppTheme.textSecondary)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: cats.length,
            itemBuilder: (_, i) => _CategoryTile(
              category: cats[i],
              onEdit: () => _showDialog(context, cat: cats[i]),
              onDelete: () => _confirmDelete(context, cats[i], provider),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(context),
        icon: const Icon(Icons.add),
        label: Text('ເພີ່ມໝວດໝູ່',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showDialog(BuildContext context, {CategoryModel? cat}) {
    final isEditing = cat != null;
    final nameController = TextEditingController(text: cat?.name ?? '');
    String selectedEmoji = cat?.icon ?? '🏪';
    String selectedColor = cat?.colorHex ?? 'FF6B6B';

    final emojis = [
      '🏪',
      '🍜',
      '🍚',
      '🍗',
      '🥬',
      '🧃',
      '🥤',
      '☕',
      '🍰',
      '🎂',
      '🍪',
      '🍫',
      '🧴',
      '🧹',
      '💊',
      '👕',
      '👟',
      '📱',
      '🔧',
      '⚡',
      '🎮',
      '📦'
    ];
    final colors = [
      'FF6B6B',
      'FF9F43',
      'FECA57',
      '48DBFB',
      '54A0FF',
      'FF6B9D',
      '00D68F',
      'A29BFE',
      'FD79A8',
      '6C5CE7'
    ];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEditing ? '✏️ ແກ້ໄຂໝວດໝູ່' : '➕ ໝວດໝູ່ໃໝ່',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Color(int.parse('FF$selectedColor', radix: 16))
                          .withAlpha(51),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(selectedEmoji,
                          style: const TextStyle(fontSize: 36)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('ຊື່ໝວດໝູ່',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameController,
                  style: GoogleFonts.poppins(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(hintText: 'ຕື່ມຊື່...'),
                ),
                const SizedBox(height: 16),
                Text('ໄອຄອນ',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: emojis.map((e) {
                    final sel = selectedEmoji == e;
                    return GestureDetector(
                      onTap: () => setS(() => selectedEmoji = e),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: sel
                              ? AppTheme.primary.withAlpha(64)
                              : AppTheme.bgCard2,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: sel ? AppTheme.primary : AppTheme.divider,
                              width: sel ? 2 : 1),
                        ),
                        child: Center(
                            child:
                                Text(e, style: const TextStyle(fontSize: 20))),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text('ສີ',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: colors.map((hex) {
                    final color = Color(int.parse('FF$hex', radix: 16));
                    final sel = selectedColor == hex;
                    return GestureDetector(
                      onTap: () => setS(() => selectedColor = hex),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: sel ? Colors.white : Colors.transparent,
                              width: sel ? 3 : 0),
                          boxShadow: sel
                              ? [
                                  BoxShadow(
                                      color: color.withAlpha(128),
                                      blurRadius: 8)
                                ]
                              : [],
                        ),
                        child: sel
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 16)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) return;
                final provider = context.read<CategoryProvider>();
                if (isEditing) {
                  cat.name = nameController.text.trim();
                  cat.icon = selectedEmoji;
                  cat.colorHex = selectedColor;
                  await provider.updateCategory(cat);
                } else {
                  await provider.addCategory(
                    name: nameController.text.trim(),
                    icon: selectedEmoji,
                    colorHex: selectedColor,
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(isEditing ? 'ບັນທຶກ' : 'ເພີ່ມ',
                  style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, CategoryModel cat, CategoryProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('ລຶບໝວດໝູ່', style: GoogleFonts.poppins()),
        content: Text('ລຶບໝວດໝູ່ "${cat.name}" ແທ້ບໍ?',
            style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteCategory(cat.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: Text('ລຶບ', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryTile({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color catColor;
    try {
      catColor = Color(int.parse('FF${category.colorHex}', radix: 16));
    } catch (_) {
      catColor = AppTheme.primary;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: catColor.withAlpha(77)),
      ),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: catColor.withAlpha(38),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(category.icon, style: const TextStyle(fontSize: 26)),
          ),
        ),
        title: Text(category.name,
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: Text('ສີ: #${category.colorHex}',
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppTheme.textSecondary)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_rounded,
                  color: AppTheme.primary, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_rounded,
                  color: AppTheme.danger, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
