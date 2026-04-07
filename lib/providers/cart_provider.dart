import 'package:flutter/foundation.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_item_model.dart';

class CartProvider extends ChangeNotifier {
  final List<SaleItemModel> _items = [];

  List<SaleItemModel> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, i) => sum + i.qty);

  double get total => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  bool get isEmpty => _items.isEmpty;

  void addProduct(ProductModel product) {
    final existingIndex = _items.indexWhere((i) => i.productId == product.id);
    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      if (existing.qty < product.stock) {
        _items[existingIndex] = SaleItemModel(
          productId: existing.productId,
          productName: existing.productName,
          qty: existing.qty + 1,
          unitPrice: existing.unitPrice,
          productEmoji: existing.productEmoji,
          productImagePath: existing.productImagePath,
        );
      }
    } else {
      if (product.stock > 0) {
        _items.add(SaleItemModel(
          productId: product.id,
          productName: product.name,
          qty: 1,
          unitPrice: product.price,
          productEmoji: product.emoji,
          productImagePath: product.imagePath,
        ));
      }
    }
    notifyListeners();
  }

  void removeProduct(String productId) {
    _items.removeWhere((i) => i.productId == productId);
    notifyListeners();
  }

  void decrementProduct(String productId) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    if (idx >= 0) {
      if (_items[idx].qty <= 1) {
        _items.removeAt(idx);
      } else {
        final existing = _items[idx];
        _items[idx] = SaleItemModel(
          productId: existing.productId,
          productName: existing.productName,
          qty: existing.qty - 1,
          unitPrice: existing.unitPrice,
          productEmoji: existing.productEmoji,
          productImagePath: existing.productImagePath,
        );
      }
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  int getQty(String productId) {
    final item = _items.firstWhere(
      (i) => i.productId == productId,
      orElse: () => SaleItemModel(
        productId: '',
        productName: '',
        qty: 0,
        unitPrice: 0,
        productEmoji: '',
      ),
    );
    return item.qty;
  }
}
