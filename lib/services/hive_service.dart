import 'package:hive_flutter/hive_flutter.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/models/category_model.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_item_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/services/report_analytics.dart';
import 'package:uuid/uuid.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  late final Box<CategoryModel> _categoriesBox;
  late final Box<ProductModel> _productsBox;
  late final Box<SaleModel> _salesBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(AppConstants.categoryTypeId)) {
      Hive.registerAdapter(CategoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.productTypeId)) {
      Hive.registerAdapter(ProductModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.saleItemTypeId)) {
      Hive.registerAdapter(SaleItemModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.saleTypeId)) {
      Hive.registerAdapter(SaleModelAdapter());
    }

    // Open boxes
    final instance = HiveService();
    instance._categoriesBox = await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
    instance._productsBox = await Hive.openBox<ProductModel>(AppConstants.productsBox);
    instance._salesBox = await Hive.openBox<SaleModel>(AppConstants.salesBox);

    // Seed default categories if empty
    if (instance._categoriesBox.isEmpty) {
      await instance._seedDefaultCategories();
    }
  }

  Future<void> _seedDefaultCategories() async {
    const uuid = Uuid();
    final defaults = AppConstants.defaultCategories;
    for (final cat in defaults) {
      final category = CategoryModel(
        id: uuid.v4(),
        name: cat['name']!,
        icon: cat['icon']!,
        colorHex: cat['color']!,
      );
      await _categoriesBox.put(category.id, category);
    }
  }

  Future<void> clearAllData() async {
    await _salesBox.clear();
    await _productsBox.clear();
    await _categoriesBox.clear();
    await _seedDefaultCategories();
  }

  Future<void> replaceAllData({
    required List<CategoryModel> categories,
    required List<ProductModel> products,
    required List<SaleModel> sales,
    bool seedDefaultCategoryIfEmpty = true,
  }) async {
    await _salesBox.clear();
    await _productsBox.clear();
    await _categoriesBox.clear();

    if (categories.isEmpty && seedDefaultCategoryIfEmpty) {
      await _seedDefaultCategories();
    } else {
      for (final category in categories) {
        await _categoriesBox.put(category.id, category);
      }
    }

    for (final product in products) {
      await _productsBox.put(product.id, product);
    }

    for (final sale in sales) {
      await _salesBox.put(sale.id, sale);
    }
  }


  // ─── Categories ───────────────────────────────────────────
  List<CategoryModel> getCategories() => _categoriesBox.values.toList();

  Future<void> addCategory(CategoryModel cat) async {
    await _categoriesBox.put(cat.id, cat);
  }

  Future<void> updateCategory(CategoryModel cat) async {
    await _categoriesBox.put(cat.id, cat);
  }

  Future<void> deleteCategory(String id) async {
    await _categoriesBox.delete(id);
  }

  // ─── Products ─────────────────────────────────────────────
  List<ProductModel> getProducts() => _productsBox.values.toList();

  ProductModel? getProductById(String id) => _productsBox.get(id);

  Future<void> addProduct(ProductModel product) async {
    await _productsBox.put(product.id, product);
  }

  Future<void> updateProduct(ProductModel product) async {
    await _productsBox.put(product.id, product);
  }

  Future<void> deleteProduct(String id) async {
    await _productsBox.delete(id);
  }

  // ─── Sales ────────────────────────────────────────────────
  List<SaleModel> getSales() {
    final sales = _salesBox.values.toList();
    sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sales;
  }

  Future<void> addSale(SaleModel sale) async {
    await _salesBox.put(sale.id, sale);
  }

  SaleModel? getSaleById(String id) => _salesBox.get(id);

  Future<void> updateSale(SaleModel sale) async {
    await _salesBox.put(sale.id, sale);
  }

  Future<void> deleteSale(String id) async {
    await _salesBox.delete(id);
  }

  // ─── Stock management ─────────────────────────────────────
  Future<void> decrementStock(String productId, int qty) async {
    final product = _productsBox.get(productId);
    if (product != null) {
      product.stock = (product.stock - qty).clamp(0, 99999);
      await _productsBox.put(productId, product);
    }
  }

  Future<void> incrementStock(String productId, int qty) async {
    final product = _productsBox.get(productId);
    if (product != null) {
      product.stock = (product.stock + qty).clamp(0, 99999);
      await _productsBox.put(productId, product);
    }
  }

  // ─── Reports ──────────────────────────────────────────────
  double getTodayRevenue() {
    final today = DateTime.now();
    return getSales()
        .where((s) =>
            s.createdAt.year == today.year &&
            s.createdAt.month == today.month &&
            s.createdAt.day == today.day)
        .fold(0.0, (sum, s) => sum + s.totalAmount);
  }

  int getTodaySalesCount() {
    final today = DateTime.now();
    return getSales()
        .where((s) =>
            s.createdAt.year == today.year &&
            s.createdAt.month == today.month &&
            s.createdAt.day == today.day)
        .length;
  }

  Map<String, double> getRevenueByDay({int days = 7}) {
    return ReportAnalytics.revenueByDay(
      getSales(),
      now: DateTime.now(),
      days: days,
    );
  }

  Map<String, double> getRevenueByMonth({int months = 6}) {
    return ReportAnalytics.revenueByMonth(
      getSales(),
      now: DateTime.now(),
      months: months,
    );
  }

  List<TopSellingProductStat> getTopSellingProducts({int limit = 10}) {
    return ReportAnalytics.topSellingProducts(
      getSales(),
      limit: limit,
    );
  }

  double getTotalProfit() {
    return ReportAnalytics.totalProfit(
      getSales(),
      getProducts(),
    );
  }
}
