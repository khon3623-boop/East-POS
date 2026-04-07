import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:sellappp/models/sale_item_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/services/hive_service.dart';
import 'package:sellappp/services/report_analytics.dart';

class SaleProvider extends ChangeNotifier {
  final HiveService _db = HiveService();
  List<SaleModel> _sales = [];
  final _uuid = const Uuid();

  List<SaleModel> get sales => List.unmodifiable(_sales);

  double get todayRevenue => _db.getTodayRevenue();
  int get todaySalesCount => _db.getTodaySalesCount();
  Map<String, double> get weeklyRevenue => _db.getRevenueByDay(days: 7);
  Map<String, double> get monthlyRevenue => _db.getRevenueByMonth(months: 6);
  List<TopSellingProductStat> get topSellingProducts =>
      _db.getTopSellingProducts(limit: 7);
  double get totalProfit => _db.getTotalProfit();

  void loadSales() {
    _sales = _db.getSales();
    notifyListeners();
  }

  Future<void> completeSale({
    required List<SaleItemModel> items,
    required double totalAmount,
    required double paidAmount,
    required String paymentMethod,
    String? note,
  }) async {
    // Take a deep snapshot of cart items so later cart mutations
    // cannot affect stored sale records.
    final saleItems = items
        .map(
          (item) => SaleItemModel(
            productId: item.productId,
            productName: item.productName,
            qty: item.qty,
            unitPrice: item.unitPrice,
            productEmoji: item.productEmoji,
            productImagePath: item.productImagePath,
          ),
        )
        .toList();

    final sale = SaleModel(
      id: _uuid.v4(),
      items: saleItems,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      change: paidAmount - totalAmount,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
      note: note,
    );

    // Decrement stock for each item
    for (final item in saleItems) {
      await _db.decrementStock(item.productId, item.qty);
    }

    await _db.addSale(sale);
    _sales = _db.getSales();
    notifyListeners();
  }

  Future<void> deleteSale(String id) async {
    await _db.deleteSale(id);
    _sales = _db.getSales();
    notifyListeners();
  }

  Future<SaleModel> updateSale({
    required String saleId,
    required List<SaleItemModel> items,
    required double totalAmount,
    required double paidAmount,
    required String paymentMethod,
    String? note,
  }) async {
    final existingSale = _db.getSaleById(saleId);
    if (existingSale == null) {
      throw Exception('ບໍ່ພົບຂໍ້ມູນໃບບິນທີ່ຕ້ອງການແກ້ໄຂ');
    }

    // Snapshot new items before any stock operation.
    final updatedItems = items
        .map(
          (item) => SaleItemModel(
            productId: item.productId,
            productName: item.productName,
            qty: item.qty,
            unitPrice: item.unitPrice,
            productEmoji: item.productEmoji,
            productImagePath: item.productImagePath,
          ),
        )
        .toList();

    final oldQtyMap = <String, int>{};
    for (final item in existingSale.items) {
      oldQtyMap.update(item.productId, (value) => value + item.qty,
          ifAbsent: () => item.qty);
    }

    final newQtyMap = <String, int>{};
    for (final item in updatedItems) {
      newQtyMap.update(item.productId, (value) => value + item.qty,
          ifAbsent: () => item.qty);
    }

    final allProductIds = <String>{...oldQtyMap.keys, ...newQtyMap.keys};

    // Validate stock before writing so update is atomic from business perspective.
    for (final productId in allProductIds) {
      final oldQty = oldQtyMap[productId] ?? 0;
      final newQty = newQtyMap[productId] ?? 0;
      if (newQty <= oldQty) continue;

      final product = _db.getProductById(productId);
      if (product == null) {
        throw Exception('ສິນຄ້າບາງລາຍການຖືກລຶບໄປແລ້ວ ບໍ່ສາມາດເພີ່ມຈຳນວນໄດ້');
      }

      // Existing sale quantities are already reserved, so add them back for validation.
      final availableForEdit = product.stock + oldQty;
      if (newQty > availableForEdit) {
        throw Exception('stock ຂອງ "${product.name}" ບໍ່ພໍສຳລັບຈຳນວນທີ່ແກ້ໄຂ');
      }
    }

    for (final productId in allProductIds) {
      final oldQty = oldQtyMap[productId] ?? 0;
      final newQty = newQtyMap[productId] ?? 0;
      final delta = newQty - oldQty;
      if (delta > 0) {
        await _db.decrementStock(productId, delta);
      } else if (delta < 0) {
        await _db.incrementStock(productId, -delta);
      }
    }

    final updatedSale = SaleModel(
      id: existingSale.id,
      items: updatedItems,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      change: paidAmount - totalAmount,
      paymentMethod: paymentMethod,
      createdAt: existingSale.createdAt,
      note: note ?? existingSale.note,
    );

    await _db.updateSale(updatedSale);
    _sales = _db.getSales();
    notifyListeners();
    return updatedSale;
  }
}
