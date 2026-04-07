import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/models/product_model.dart';

import 'package:sellappp/providers/cart_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/widgets/checkout_dialog.dart';
import 'dart:io';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _formatter = NumberFormat('#,###', 'en_US');
  final _searchController = TextEditingController();


  String _fmt(double v) => _formatter.format(v);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: isWide
          ? Row(
              children: [
                Expanded(flex: 3, child: _buildProductsSection()),
                Container(width: 1, color: AppTheme.divider),
                SizedBox(width: 340, child: _buildCartSection()),
              ],
            )
          : _buildProductsSection(),
    );
  }

  Widget _buildProductsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoriesHeader(),
        Expanded(child: _buildProductGrid()),
      ],
    );
  }

  Widget _buildCategoriesHeader() {
    return Consumer<CategoryProvider>(
      builder: (_, provider, __) {
        final categories = provider.categories;
        final String? selectedId =
            context.watch<ProductProvider>().selectedCategoryId;
        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            border: Border(bottom: BorderSide(color: AppTheme.divider)),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: categories.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) {
                return _buildCategoryChip(
                    'ທັງໝົດ', '📦', selectedId == null || selectedId.isEmpty, '');
              }
              final cat = categories[i - 1];
              return _buildCategoryChip(
                  cat.name, '', selectedId == cat.id, cat.id);
                           },
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(
      String name, String emoji, bool isSelected, String id) {
    return GestureDetector(
      onTap: () {
        context.read<ProductProvider>().setCategory(id.isEmpty ? '' : id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.bgDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.divider,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withAlpha(51),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji.isNotEmpty) ...[
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
            ],
            Text(
              name,
              style: GoogleFonts.poppins(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return Consumer2<ProductProvider, CartProvider>(
      builder: (_, productProvider, cart, __) {
        final products = productProvider.filteredProducts;
        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('📦', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  'ບໍ່ມີສິນຄ້າ\nໄປເພີ່ມທີ່ແທັບ "ສິນຄ້າ"',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                ),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 150,
            childAspectRatio: 0.65,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (_, i) => _buildProductCard(products[i], cart),
        );
      },
    );
  }

  Widget _buildProductCard(ProductModel product, CartProvider cart) {
    final qty = cart.getQty(product.id);
    final outOfStock = product.stock <= 0;
    return GestureDetector(
      onTap: outOfStock ? null : () => cart.addProduct(product),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: qty > 0 ? AppTheme.primary.withAlpha(20) : AppTheme.bgCard2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: qty > 0 ? AppTheme.primary : AppTheme.primaryLight.withAlpha(50),
                width: qty > 0 ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: (product.imagePath != null && product.imagePath!.isNotEmpty)
                        ? Image.file(
                            File(product.imagePath!),
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: AppTheme.bgDark.withAlpha(50),
                            child: Center(
                              child: Icon(Icons.photo_outlined,
                                  color: AppTheme.primaryLight, size: 36),
                            ),
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${AppConstants.currency} ${_fmt(product.price)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF29B6F6),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              outOfStock ? 'ໝົດ' : 'ໄວ: ${product.stock}',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: outOfStock
                                    ? AppTheme.danger
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (qty > 0)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.bgDark, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withAlpha(80),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Center(
                  child: Text(
                    '$qty',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: outOfStock ? AppTheme.divider : AppTheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.add,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          if (outOfStock)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(150),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text('ໝົດ',
                      style: GoogleFonts.poppins(
                          color: AppTheme.danger,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCartSection() {
    return Consumer<CartProvider>(
      builder: (_, cart, __) {
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppTheme.bgCard,
              child: Row(
                children: [
                  Icon(Icons.shopping_basket_rounded,
                      color: AppTheme.primary, size: 22),
                  const SizedBox(width: 8),
                  Text('ກະຕ່າສິນຄ້າ',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                          fontSize: 16)),
                  const Spacer(),
                  if (!cart.isEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.delete_sweep, size: 16),
                      label: Text('ລ້າງ',
                          style: GoogleFonts.poppins(fontSize: 13)),
                      style: TextButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4)),
                      onPressed: cart.clear,
                    ),
                ],
              ),
            ),
            Expanded(
              child: cart.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🛒', style: TextStyle(fontSize: 32)),
                            Text('ກົດສິນຄ້າເພື່ອເພີ່ມ',
                                style: GoogleFonts.poppins(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        itemCount: cart.items.length,
                        itemBuilder: (_, i) {
                          final item = cart.items[i];
                          return ListTile(
                            dense: true,
                            leading: Builder(
                              builder: (ctx) {
                                final prod = context
                                    .read<ProductProvider>()
                                    .products
                                    .firstWhere(
                                      (p) => p.id == item.productId,
                                      orElse: () => ProductModel(
                                          id: '',
                                          name: '',
                                          categoryId: '',
                                          price: 0,
                                          stock: 0,
                                          unit: '',
                                          emoji: ''),
                                    );
                                return (prod.imagePath != null &&
                                        prod.imagePath!.isNotEmpty)
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(3),
                                        child: Image.file(
                                          File(prod.imagePath!),
                                          width: 40,
                                          height: 40,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppTheme.bgCard2,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Icon(Icons.photo,
                                            size: 20,
                                            color: AppTheme.primaryLight),
                                      );
                              },
                            ),
                            title: Text(item.productName,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary)),
                            subtitle: Text(
                                '${AppConstants.currency} ${_fmt(item.unitPrice)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppTheme.accent)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _qtyButton(
                                    Icons.remove,
                                    () =>
                                        cart.decrementProduct(item.productId)),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text('${item.qty}',
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary)),
                                ),
                                _qtyButton(
                                  Icons.add,
                                  () {
                                    final product = context
                                        .read<ProductProvider>()
                                        .products
                                        .firstWhere(
                                            (p) => p.id == item.productId,
                                            orElse: () => ProductModel(
                                                id: '',
                                                name: '',
                                                categoryId: '',
                                                price: 0,
                                                stock: 0,
                                                unit: '',
                                                emoji: ''));
                                    cart.addProduct(product);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
            ),
            Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  border: Border(top: BorderSide(color: AppTheme.divider)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ລວມທັງໝົດ',
                            style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary, fontSize: 13)),
                        Text(
                          '${AppConstants.currency} ${_fmt(cart.total)}',
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accent),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.payment_rounded, size: 18),
                        label: Text('ຊຳລະເງິນ',
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        onPressed:
                            cart.isEmpty ? null : () => showCheckoutDialog(context, cart),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          disabledBackgroundColor: AppTheme.divider,
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.bgCard2,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Icon(icon, size: 16, color: AppTheme.textPrimary),
      ),
    );
  }


}
