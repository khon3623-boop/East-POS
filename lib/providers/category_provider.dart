import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:sellappp/models/category_model.dart';
import 'package:sellappp/services/hive_service.dart';

class CategoryProvider extends ChangeNotifier {
  final HiveService _db = HiveService();
  List<CategoryModel> _categories = [];
  final _uuid = const Uuid();

  List<CategoryModel> get categories => List.unmodifiable(_categories);

  void loadCategories() {
    _categories = _db.getCategories();
    notifyListeners();
  }

  Future<void> addCategory({
    required String name,
    required String icon,
    required String colorHex,
  }) async {
    final cat = CategoryModel(
      id: _uuid.v4(),
      name: name,
      icon: icon,
      colorHex: colorHex,
    );
    await _db.addCategory(cat);
    _categories = _db.getCategories();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel cat) async {
    await _db.updateCategory(cat);
    _categories = _db.getCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    _categories = _db.getCategories();
    notifyListeners();
  }
}
