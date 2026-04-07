import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/services/hive_service.dart';

class ProductProvider extends ChangeNotifier {
  final HiveService _db = HiveService();
  List<ProductModel> _products = [];
  String _searchQuery = '';
  String _selectedCategoryId = '';
  final _uuid = const Uuid();

  List<ProductModel> get products => _products;
  String get searchQuery => _searchQuery;
  String get selectedCategoryId => _selectedCategoryId;

  List<ProductModel> get filteredProducts {
    List<ProductModel> result = _products;

    if (_selectedCategoryId.isNotEmpty) {
      result = result.where((p) => p.categoryId == _selectedCategoryId).toList();
    }

    if (_searchQuery.isNotEmpty) {
      result = result
          .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // ຈັດໃຫ້ສິນຄ້າທີ່ໝົດ stock ຢູ່ລຸ່ມສຸດ
    result = [...result]..sort((a, b) {
        final aOut = a.stock <= 0 ? 1 : 0;
        final bOut = b.stock <= 0 ? 1 : 0;
        if (aOut != bOut) return aOut - bOut;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return result;
  }

  void loadProducts() {
    _products = _db.getProducts();
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategory(String id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  Future<void> addProduct({
    required String name,
    required String categoryId,
    required double price,
    required int stock,
    required String unit,
    required String emoji,
    String? description,
    double? costPrice,
    String? imagePath,
    String? barcode,
  }) async {
    final product = ProductModel(
      id: _uuid.v4(),
      name: name,
      categoryId: categoryId,
      price: price,
      stock: stock,
      unit: unit,
      emoji: emoji,
      description: description,
      costPrice: costPrice,
      imagePath: imagePath,
      barcode: barcode,
    );
    await _db.addProduct(product);
    _products = _db.getProducts();
    notifyListeners();
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db.updateProduct(product);
    _products = _db.getProducts();
    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    await _db.deleteProduct(id);
    _products = _db.getProducts();
    notifyListeners();
  }
}
