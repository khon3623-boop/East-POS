import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/models/category_model.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/screens/products/add_edit_product_screen.dart';
import 'dart:io';

/// ໜ້າ "ຮ້ານ" — ລວມ ສິນຄ້າ + ໝວດໝູ່ ໄວ້ໂດຍໃຊ້ TabBar ພາຍໃນ
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _tabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onFabPressed() {
    if (_tabIndex == 0) {
      _addProduct();
    } else {
      _addCategory();
    }
  }

  void _addProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditProductScreen(product: null)),
    ).then((_) => context.read<ProductProvider>().loadProducts());
  }

  void _addCategory() {
    _showCategoryDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Column(
        children: [
          // ── Internal Tab Switcher ──────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.divider),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500, fontSize: 13),
                labelColor: Colors.white,
                unselectedLabelColor: AppTheme.textSecondary,
                padding: const EdgeInsets.all(4),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.inventory_2_outlined, size: 18),
                    text: 'ສິນຄ້າ',
                    iconMargin: EdgeInsets.only(bottom: 2),
                  ),
                  Tab(
                    icon: Icon(Icons.category_outlined, size: 18),
                    text: 'ໝວດໝູ່',
                    iconMargin: EdgeInsets.only(bottom: 2),
                  ),
                ],
              ),
            ),
          ),

          // ── Tab Content ────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ProductsTab(onAdd: _addProduct),
                _CategoriesTab(onAdd: _addCategory),
              ],
            ),
          ),
        ],
      ),

      // ── FAB changes label based on active tab ───────────
      floatingActionButton: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: FloatingActionButton.extended(
          key: ValueKey(_tabIndex),
          onPressed: _onFabPressed,
          backgroundColor: AppTheme.primary,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            _tabIndex == 0 ? 'ເພີ່ມສິນຄ້າ' : 'ເພີ່ມໝວດໝູ່',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  PRODUCTS TAB
// ══════════════════════════════════════════════════
class _ProductsTab extends StatefulWidget {
  final VoidCallback onAdd;
  const _ProductsTab({required this.onAdd});

  @override
  State<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<_ProductsTab> {
  final _formatter = NumberFormat('#,###', 'en_US');
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProductProvider, CategoryProvider>(
      builder: (_, productProvider, catProvider, __) {
        final products = productProvider.filteredProducts;
        final hasSearch = productProvider.searchQuery.trim().isNotEmpty;

        return Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: productProvider.setSearch,
                  style: GoogleFonts.poppins(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'ຄົ້ນຫາສິນຄ້າ...',
                    hintStyle: GoogleFonts.poppins(
                        color: AppTheme.textSecondary, fontSize: 13),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: AppTheme.textSecondary),
                    suffixIcon: hasSearch
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              productProvider.setSearch('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 13),
                  ),
                ),
              ),
            ),

            // List or empty state
            Expanded(
              child: products.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('📦',
                              style: TextStyle(fontSize: 52)),
                          const SizedBox(height: 12),
                          Text(
                            hasSearch
                                ? 'ບໍ່ພົບສິນຄ້າທີ່ຄົ້ນຫາ'
                                : 'ຍັງບໍ່ມີສິນຄ້າ',
                            style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary, fontSize: 15),
                          ),
                          if (!hasSearch) ...[
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.add),
                              label: Text('ເພີ່ມສິນຄ້າທຳອິດ',
                                  style: GoogleFonts.poppins()),
                              onPressed: widget.onAdd,
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primary),
                            ),
                          ],
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
                      itemCount: products.length,
                      itemBuilder: (_, i) {
                        final p = products[i];
                        final cat = catProvider.categories
                            .cast<CategoryModel?>()
                            .firstWhere((c) => c?.id == p.categoryId,
                                orElse: () => null);
                        final catDisplay =
                            cat != null ? '${cat.icon} ${cat.name}' : '';
                        return _ProductTile(
                          product: p,
                          catName: catDisplay,
                          formatter: _formatter,
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    AddEditProductScreen(product: p)),
                          ).then((_) => context
                              .read<ProductProvider>()
                              .loadProducts()),
                          onDelete: () => _confirmDelete(context, p),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('ລຶບສິນຄ້າ', style: GoogleFonts.poppins()),
        content: Text('ທ່ານຕ້ອງການລຶບ "${product.name}" ແທ້ບໍ?',
            style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ຍົກເລີກ', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ProductProvider>().deleteProduct(product.id);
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

// ══════════════════════════════════════════════════
//  CATEGORIES TAB
// ══════════════════════════════════════════════════
class _CategoriesTab extends StatelessWidget {
  final VoidCallback onAdd;
  const _CategoriesTab({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (_, provider, __) {
        final cats = provider.categories;
        if (cats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🗂️', style: TextStyle(fontSize: 52)),
                const SizedBox(height: 12),
                Text('ຍັງບໍ່ມີໝວດໝູ່',
                    style: GoogleFonts.poppins(
                        color: AppTheme.textSecondary, fontSize: 15)),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text('ເພີ່ມໝວດໝູ່ທຳອິດ',
                      style: GoogleFonts.poppins()),
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
          itemCount: cats.length,
          itemBuilder: (_, i) => _CategoryTile(
            category: cats[i],
            onEdit: () => _showCategoryDialog(context, cat: cats[i]),
            onDelete: () => _confirmCatDelete(context, cats[i], provider),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════
//  PRODUCT TILE
// ══════════════════════════════════════════════════
class _ProductTile extends StatelessWidget {
  final ProductModel product;
  final String catName;
  final NumberFormat formatter;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductTile({
    required this.product,
    required this.catName,
    required this.formatter,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final lowStock = product.stock <= 5 && product.stock > 0;
    final outOfStock = product.stock == 0;
    final stockText = outOfStock ? 'ໝົດ' : '${product.stock} ${product.unit}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: outOfStock
              ? AppTheme.danger.withAlpha(80)
              : lowStock
                  ? AppTheme.warning.withAlpha(80)
                  : AppTheme.divider,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: (product.imagePath != null &&
                product.imagePath!.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(product.imagePath!),
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                ),
              )
            : Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.bgCard2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(Icons.photo_outlined,
                      color: AppTheme.primaryLight, size: 26),
                ),
              ),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: outOfStock
                    ? AppTheme.danger.withAlpha(38)
                    : lowStock
                        ? AppTheme.warning.withAlpha(38)
                        : AppTheme.success.withAlpha(38),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                stockText,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  color: outOfStock
                      ? AppTheme.danger
                      : lowStock
                          ? AppTheme.warning
                          : AppTheme.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (catName.isNotEmpty)
              Text(catName,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppTheme.textSecondary)),
            Text(
              '${AppConstants.currency} ${formatter.format(product.price)}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppTheme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(Icons.edit_rounded,
                  color: AppTheme.primary, size: 20),
              onPressed: onEdit,
            ),
            const SizedBox(width: 8),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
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

// ══════════════════════════════════════════════════
//  CATEGORY TILE
// ══════════════════════════════════════════════════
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: catColor.withAlpha(38),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(category.icon,
                style: const TextStyle(fontSize: 26)),
          ),
        ),
        title: Text(category.name,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: catColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 6),
            Text('#${category.colorHex}',
                style: GoogleFonts.poppins(
                    fontSize: 11, color: AppTheme.textSecondary)),
          ],
        ),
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

// ══════════════════════════════════════════════════
//  SHARED DIALOG: Add / Edit Category
// ══════════════════════════════════════════════════
void _showCategoryDialog(BuildContext context, {CategoryModel? cat}) {
  final isEditing = cat != null;
  final nameController = TextEditingController(text: cat?.name ?? '');
  String selectedEmoji = cat?.icon ?? '🏪';
  String selectedColor = cat?.colorHex ?? 'FF6B6B';

  final emojis = [
    '🏪','🍜','🍚','🍗','🥬','🧃','🥤','☕','🍰','🎂',
    '🍪','🍫','🧴','🧹','💊','👕','👟','📱','🔧','⚡',
    '🎮','📦','🛒','🥩','🫙','🍶','🏺','🛍️','📋','🎯'
  ];
  final colors = [
    'FF6B6B','FF9F43','FECA57','48DBFB',
    '54A0FF','FF6B9D','00D68F','A29BFE','FD79A8','6C5CE7'
  ];

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(
          isEditing ? '✏️ ແກ້ໄຂໝວດໝູ່' : '➕ ໝວດໝູ່ໃໝ່',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Color(int.parse('FF$selectedColor', radix: 16))
                        .withAlpha(51),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(selectedEmoji,
                        style: const TextStyle(fontSize: 38)),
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
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: sel
                            ? AppTheme.primary.withAlpha(64)
                            : AppTheme.bgCard2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? AppTheme.primary : AppTheme.divider,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Center(
                          child: Text(e,
                              style: const TextStyle(fontSize: 20))),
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
                  final color =
                      Color(int.parse('FF$hex', radix: 16));
                  final sel = selectedColor == hex;
                  return GestureDetector(
                    onTap: () => setS(() => selectedColor = hex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: sel
                              ? Colors.white
                              : Colors.transparent,
                          width: sel ? 3 : 0,
                        ),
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

void _confirmCatDelete(
    BuildContext context, CategoryModel cat, CategoryProvider provider) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: AppTheme.bgCard,
      title: Text('ລຶບໝວດໝູ່', style: GoogleFonts.poppins()),
      content: Text('ລຶບໝວດໝູ່ "${cat.name}" ແທ້ບໍ?',
          style:
              GoogleFonts.poppins(color: AppTheme.textSecondary)),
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
          style:
              ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
          child: Text('ລຶບ', style: GoogleFonts.poppins()),
        ),
      ],
    ),
  );
}
