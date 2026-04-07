import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/core/widgets/responsive_layout.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/screens/pos/pos_screen.dart';
import 'package:sellappp/screens/sales/sales_history_screen.dart';
import 'package:sellappp/screens/reports/reports_screen.dart';
import 'package:sellappp/screens/products/add_edit_product_screen.dart';
import 'package:sellappp/screens/products/barcode_scanner_screen.dart';
import 'package:sellappp/widgets/app_banner_ad.dart';
import 'package:sellappp/widgets/app_bottom_banner_ad.dart';
import 'package:sellappp/services/ad_service.dart';
import 'package:sellappp/providers/cart_provider.dart';
import 'package:sellappp/widgets/checkout_dialog.dart';
import 'package:sellappp/screens/sentry_test_screen.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/screens/shop/shop_screen.dart';
import 'package:sellappp/screens/settings/settings_screen.dart';
import 'package:sellappp/screens/settings/pin_verify_screen.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isSearching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  final List<Widget> _screens = const [
    PosScreen(),
    ShopScreen(), // ຮ້ານ: Products + Categories merged
    SettingsScreen(), // ຕັ້ງຄ່າ: was Categories
    SalesHistoryScreen(),
    ReportsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
      context.read<ProductProvider>().loadProducts();
      context.read<SaleProvider>().loadSales();

      // ສະແດງແບນເນີໂຄສະນາຕອນເລີ່ມຕົ້ນແອັບ (ຖ້າບໍ່ເຄີຍສະແດງມາກ່ອນ)
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          AppStartupAdDialog.showIfNeeded(context);
        }
      });
    });
  }

  void _onItemTapped(int index) async {
    // Intercept History (3) and Reports (4) — ຖ້າມີ PIN ຕັ້ງໄວ້ ຈຶ່ງຖາມ
    if ((index == 3 || index == 4) && _currentIndex != index) {
      final pinService = context.read<PinService>();

      if (pinService.isPinEnabled()) {
        // PIN ຕັ້ງຢູ່ ແລະ ເປີດໃຊ້ງານຢູ່ → ຕ້ອງ Verify ກ່ອນ
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => PinVerifyScreen(pinService: pinService)),
        );
        if (result != true || !mounted) return;
      }
      // ບໍ່ມີ PIN → ເຂົ້າໄດ້ເລີຍ ບໍ່ຖາມຫຍັງ
    }

    if (index == 3 && _currentIndex != 3) {
      _showHistoryAds();
    }
    if (index == 4 && _currentIndex != 4) {
      _showReportsAds();
    }
    setState(() => _currentIndex = index);
  }

  /// ສະແດງໂຄສະນາຄັ້ງດຽວເມື່ອເຂົ້າໜ້າປະຫວັດ
  Future<void> _showHistoryAds() async {
    if (!mounted) return;
    await AppStartupAdDialog.showForce(context);
    AdService.instance.loadInterstitial();
  }

  /// ສະແດງໂຄສະນາຄັ້ງດຽວເມື່ອເຂົ້າໜ້າລາຍງານ
  Future<void> _showReportsAds() async {
    if (!mounted) return;
    await AppStartupAdDialog.showForce(context);
    AdService.instance.loadInterstitial();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = ResponsiveLayout.maxContentWidth(constraints.maxWidth);

        return Scaffold(
          body: Column(
            children: [
                // ==========================================================
                // [1] ແຖບ Logo (Blue Header) ແຍກອອກມາຕ່າງຫາກ
                // ==========================================================
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: _buildLogoLayer(context),
                  ),
                ),

                // ==========================================================
                // [2] ເນື້ອຫາຂອງແຕ່ລະໜ້າ (ປ່ຽນໄປຕາມແຖບດ້ານລຸ່ມ)
                // ==========================================================
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: IndexedStack(
                      index: _currentIndex,
                      children: _screens,
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBottomBannerAd(currentIndex: _currentIndex),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppTheme.divider),
                  ),
                ),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: _onItemTapped,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.point_of_sale_rounded),
                      label: 'ຈັດການ',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.storefront_rounded),
                      label: 'ຮ້ານ',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.settings_rounded),
                      label: 'ຕັ້ງຄ່າ',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.receipt_long_rounded),
                      label: 'ປະຫວັດ',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.bar_chart_rounded),
                      label: 'ລາຍງານ',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// ສ້າງ Layer ຂອງ Logo ແລະ ຊື່ແອັບ (ສຳລັບສະແດງຕອນບໍ່ມີໂຄສະນາ)
  Widget _buildLogoLayer(BuildContext context) {
    const headerColor = Color(0xFF1E88E5);
    const headerContentHeight = 40.0;
    final topInset = MediaQuery.of(context).padding.top;

    if (_isSearching && _currentIndex == 0) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: headerColor,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Container(
          height: headerContentHeight + topInset,
          width: double.infinity,
          color: headerColor,
          padding: EdgeInsets.only(top: topInset, left: 16, right: 16),
          child: Transform.translate(
            offset: const Offset(0, -3),
            child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 16),
                cursorColor: Colors.white,
                onChanged: (v) => context.read<ProductProvider>().setSearch(v),
                decoration: InputDecoration(
                  hintText: 'ຄົ້ນຫາສິນຄ້າ...',
                  filled: false,
                  fillColor: Colors.transparent,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  hintStyle:
                      GoogleFonts.poppins(color: Colors.white.withAlpha(200)),
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                setState(() {
                  _isSearching = false;
                  _searchController.clear();
                  context.read<ProductProvider>().setSearch('');
                });
              },
            ),
          ],
            ),
          ),
        ),
      );
    }

    final titles = [
      '', // Tab 0: POS logo
      '🏪 ຮ້ານຂອງຂ້ອຍ', // Tab 1: Shop (Products + Categories)
      '⚙️ ຕັ້ງຄ່າ', // Tab 2: Settings
      '📜 ປະຫວັດການຂາຍ', // Tab 3
      '📊 ລາຍງານການຂາຍ', // Tab 4
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: headerColor,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        height: headerContentHeight + topInset,
        width: double.infinity,
        color: headerColor, // ສີຟ້າຕາມຮູບ
        padding: EdgeInsets.only(top: topInset, left: 16, right: 16),
        child: Transform.translate(
          offset: const Offset(0, -3),
          child: Row(
        children: [
          if (_currentIndex == 0) ...[
            SizedBox(
              width: 40,
              height: 40,
              child: Transform.scale(
                scale: 1.50,
                child: Image.asset(
                  'assets/images/homelogo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 1),
            Text(
              'Easy',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontSize: 20,
                letterSpacing: -0.5,
              ),
            ),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  Color(0xFFD4F64D),
                  Color(0xFF40E5A7),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(bounds),
              child: Text(
                'POS',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const Spacer(),
            Consumer<CartProvider>(
              builder: (context, cart, _) => Badge(
                label: Text(cart.itemCount.toString()),
                isLabelVisible: cart.itemCount > 0,
                backgroundColor: AppTheme.accent,
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined,
                      color: Colors.white, size: 24),
                  onPressed: () => _showGlobalCart(context, cart),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white, size: 24),
              onPressed: () => setState(() => _isSearching = true),
            ),
          ] else ...[
            Text(
              titles[_currentIndex],
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 18,
              ),
            ),
            const Spacer(),
            if (_currentIndex == 1)
              IconButton(
                icon: const Icon(Icons.qr_code_scanner_rounded,
                    color: Colors.white, size: 28),
                onPressed: () async {
                  final code = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const BarcodeScannerScreen()),
                  );
                  if (code != null && code is String && mounted) {
                    final productProvider = context.read<ProductProvider>();
                    final existing = productProvider.products
                        .cast<ProductModel?>()
                        .firstWhere(
                          (p) => p?.barcode == code,
                          orElse: () => null,
                        );
                    if (existing != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                AddEditProductScreen(product: existing)),
                      ).then((_) =>
                          context.read<ProductProvider>().loadProducts());
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => AddEditProductScreen(
                                product: null, initialBarcode: code)),
                      ).then((_) =>
                          context.read<ProductProvider>().loadProducts());
                    }
                  }
                },
              ),
            if (_currentIndex == 4)
              IconButton(
                tooltip: 'Sentry Test',
                icon: const Icon(Icons.shield_rounded,
                    color: Colors.white, size: 26),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SentryTestScreen()),
                ),
              ),
          ],
          ],
          ),
        ),
      ),
    );
  }

  /// ສະແດງຕະກ່າສິນຄ້າ (Global Cart)
  void _showGlobalCart(BuildContext context, CartProvider cart) {
    final moneyFmt = NumberFormat('#,###', 'en_US');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      // ເຮັດໃຫ້ເບິ່ງຄືວ່າ "immediate" ໂດຍການຫຼຸດ curve ຫຼື animation
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer<CartProvider>(
        builder: (ctxConsumer, activeCart, _) => Container(
          height: MediaQuery.of(ctx).size.height * 0.75,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Text('🛒 ຕະກ່າສິນຄ້າ',
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  if (!activeCart.isEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.delete_sweep, size: 20),
                      label: Text('ລ້າງ',
                          style: GoogleFonts.poppins(fontSize: 14)),
                      style: TextButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8)),
                      onPressed: activeCart.clear,
                    ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 28),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: activeCart.items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('💨', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text('ຕະກ່າຍັງວ່າງຢູ່',
                                style: GoogleFonts.poppins(
                                    color: AppTheme.textSecondary)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: activeCart.items.length,
                        itemBuilder: (ctx, i) {
                          final item = activeCart.items[i];
                          return ListTile(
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
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          File(prod.imagePath!),
                                          width: 48,
                                          height: 48,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: AppTheme.bgCard2,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(Icons.photo_outlined,
                                            size: 24,
                                            color: AppTheme.primaryLight),
                                      );
                              },
                            ),
                            title: Text(item.productName,
                                style: GoogleFonts.poppins(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                '${AppConstants.currency} ${moneyFmt.format(item.unitPrice)}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove_circle_outline,
                                      color: AppTheme.danger),
                                  onPressed: () => activeCart
                                      .decrementProduct(item.productId),
                                ),
                                Text('${item.qty}',
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16)),
                                IconButton(
                                  icon: Icon(Icons.add_circle_outline,
                                      color: AppTheme.success),
                                  onPressed: () {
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
                                                emoji: ''));
                                    if (prod.id.isNotEmpty) {
                                      activeCart.addProduct(prod);
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ລວມທັງໝົດ',
                        style: GoogleFonts.poppins(
                            color: AppTheme.textSecondary, fontSize: 14)),
                    Text(
                      '${AppConstants.currency} ${moneyFmt.format(activeCart.total)}',
                      style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.accent),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: activeCart.isEmpty
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          showCheckoutDialog(context, activeCart);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('ຊຳລະເງິນ',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
