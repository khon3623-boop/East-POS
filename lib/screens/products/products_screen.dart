import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/screens/products/add_edit_product_screen.dart';
import 'dart:io';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _formatter = NumberFormat('#,###', 'en_US');
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Consumer2<ProductProvider, CategoryProvider>(
        builder: (_, productProvider, catProvider, __) {
          final products = productProvider.filteredProducts;
          final hasSearch = productProvider.searchQuery.trim().isNotEmpty;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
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
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppTheme.textSecondary,
                      ),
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
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('📦', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text(
                              hasSearch ? 'ບໍ່ພົບສິນຄ້າທີ່ຄົ້ນຫາ' : 'ບໍ່ມີສິນຄ້າ',
                              style: GoogleFonts.poppins(
                                  color: AppTheme.textSecondary, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            if (!hasSearch)
                              ElevatedButton.icon(
                                icon: const Icon(Icons.add),
                                label: const Text('ເພີ່ມສິນຄ້າ'),
                                onPressed: () => _goToAddEdit(context, null),
                              ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        itemCount: products.length,
                        itemBuilder: (_, i) {
                          final p = products[i];
                          final hasCat =
                              catProvider.categories.any((c) => c.id == p.categoryId);
                          String catDisplay = '';
                          if (hasCat) {
                            final cat = catProvider.categories
                                .firstWhere((c) => c.id == p.categoryId);
                            catDisplay = '${cat.icon} ${cat.name}';
                          }
                          return _ProductTile(
                            product: p,
                            catName: catDisplay,
                            formatter: _formatter,
                            onEdit: () => _goToAddEdit(context, p),
                            onDelete: () => _confirmDelete(context, p),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _goToAddEdit(context, null),
        icon: const Icon(Icons.add),
        label: Text('ເພີ່ມສິນຄ້າ',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _goToAddEdit(BuildContext context, ProductModel? product,
      {String? initialBarcode}) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AddEditProductScreen(
              product: product, initialBarcode: initialBarcode)),
    ).then((_) => context.read<ProductProvider>().loadProducts());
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
    final lowStock = product.stock <= 5;
    final stockText = product.stock == 0 ? 'ໝົດ' : '${product.stock} ${product.unit}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: lowStock && product.stock > 0
              ? AppTheme.warning.withAlpha(128)
              : AppTheme.divider,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: (product.imagePath != null && product.imagePath!.isNotEmpty)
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
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 86),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: product.stock == 0
                      ? AppTheme.danger.withAlpha(38)
                      : lowStock
                          ? AppTheme.warning.withAlpha(38)
                          : AppTheme.success.withAlpha(38),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    stockText,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: product.stock == 0
                          ? AppTheme.danger
                          : lowStock
                              ? AppTheme.warning
                              : AppTheme.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
              icon:
                  Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20),
              onPressed: onEdit,
            ),
            const SizedBox(width: 8),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon:
                  Icon(Icons.delete_rounded, color: AppTheme.danger, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
