import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sellappp/models/category_model.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_item_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/services/hive_service.dart';

class BackupValidationResult {
  final bool isValid;
  final String message;
  final int categoriesCount;
  final int productsCount;
  final int salesCount;

  const BackupValidationResult({
    required this.isValid,
    required this.message,
    this.categoriesCount = 0,
    this.productsCount = 0,
    this.salesCount = 0,
  });
}

class BackupImportData {
  final List<CategoryModel> categories;
  final List<ProductModel> products;
  final List<SaleModel> sales;

  const BackupImportData({
    required this.categories,
    required this.products,
    required this.sales,
  });
}

class BackupService {
  static Future<bool> requestStoragePermission() async {
    return true;
  }

  static Future<String> exportBackup() async {
    final hive = HiveService();
    final backupData = {
      'schemaVersion': 1,
      'timestamp': DateTime.now().toIso8601String(),
      'categories': hive
          .getCategories()
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'icon': c.icon,
                'colorHex': c.colorHex,
              })
          .toList(),
      'products': hive
          .getProducts()
          .map((p) => {
                'id': p.id,
                'name': p.name,
                'categoryId': p.categoryId,
                'price': p.price,
                'costPrice': p.costPrice,
                'stock': p.stock,
                'unit': p.unit,
                'description': p.description,
                'barcode': p.barcode,
                'emoji': p.emoji,
                'imagePath': p.imagePath,
              })
          .toList(),
      'sales': hive
          .getSales()
          .map((s) => {
                'id': s.id,
                'totalAmount': s.totalAmount,
                'paidAmount': s.paidAmount,
                'change': s.change,
                'paymentMethod': s.paymentMethod,
                'createdAt': s.createdAt.toIso8601String(),
                'note': s.note,
                'items': s.items
                    .map((i) => {
                          'productId': i.productId,
                          'productName': i.productName,
                          'qty': i.qty,
                          'unitPrice': i.unitPrice,
                          'productEmoji': i.productEmoji,
                          'productImagePath': i.productImagePath,
                        })
                    .toList(),
              })
          .toList(),
    };

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/backups');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final filePath =
          '${dir.path}/EasyPOS_Backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File(filePath);
      await file.writeAsString(jsonEncode(backupData));
      return filePath;
    } catch (e) {
      debugPrint('Export error: $e');
      return '';
    }
  }

  static Future<bool> shareBackupFile(String filePath) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'EasyPOS Backup File',
      );
      return true;
    } catch (e) {
      debugPrint('Share backup error: $e');
      return false;
    }
  }

  static BackupValidationResult validateBackupJsonString(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map<String, dynamic>) {
        return const BackupValidationResult(
          isValid: false,
          message: 'Backup JSON ບໍ່ຖືກຮູບແບບ object',
        );
      }
      return validateBackupPayload(decoded);
    } catch (_) {
      return const BackupValidationResult(
        isValid: false,
        message: 'ບໍ່ສາມາດອ່ານ JSON ໄດ້',
      );
    }
  }

  static BackupValidationResult validateBackupPayload(Map<String, dynamic> data) {
    final categories = data['categories'];
    final products = data['products'];
    final sales = data['sales'];

    if (categories is! List || products is! List || sales is! List) {
      return const BackupValidationResult(
        isValid: false,
        message: 'ໂຄງສ້າງ backup ຂາດ categories/products/sales',
      );
    }

    for (final c in categories) {
      if (c is! Map<String, dynamic> ||
          !_hasText(c['id']) ||
          !_hasText(c['name']) ||
          !_hasText(c['icon']) ||
          !_hasText(c['colorHex'])) {
        return const BackupValidationResult(
          isValid: false,
          message: 'ຂໍ້ມູນ categories ບໍ່ຖືກຕ້ອງ',
        );
      }
    }

    for (final p in products) {
      if (p is! Map<String, dynamic> ||
          !_hasText(p['id']) ||
          !_hasText(p['name']) ||
          !_hasText(p['categoryId']) ||
          !_isNumber(p['price']) ||
          !_isNumber(p['stock'])) {
        return const BackupValidationResult(
          isValid: false,
          message: 'ຂໍ້ມູນ products ບໍ່ຖືກຕ້ອງ',
        );
      }
    }

    for (final s in sales) {
      if (s is! Map<String, dynamic> ||
          !_hasText(s['id']) ||
          !_isNumber(s['totalAmount']) ||
          !_isNumber(s['paidAmount']) ||
          !_hasText(s['paymentMethod']) ||
          !_hasText(s['createdAt']) ||
          s['items'] is! List) {
        return const BackupValidationResult(
          isValid: false,
          message: 'ຂໍ້ມູນ sales ບໍ່ຖືກຕ້ອງ',
        );
      }
    }

    return BackupValidationResult(
      isValid: true,
      message: 'ກວດສອບສຳເລັດ',
      categoriesCount: categories.length,
      productsCount: products.length,
      salesCount: sales.length,
    );
  }

  static BackupImportData parseBackupPayload(Map<String, dynamic> data) {
    final categories = <CategoryModel>[];
    final products = <ProductModel>[];
    final sales = <SaleModel>[];

    for (final c in (data['categories'] as List<dynamic>)) {
      final map = c as Map<String, dynamic>;
      categories.add(
        CategoryModel(
          id: map['id'].toString(),
          name: map['name'].toString(),
          icon: map['icon'].toString(),
          colorHex: map['colorHex'].toString(),
        ),
      );
    }

    for (final p in (data['products'] as List<dynamic>)) {
      final map = p as Map<String, dynamic>;
      products.add(
        ProductModel(
          id: map['id'].toString(),
          name: map['name'].toString(),
          categoryId: map['categoryId'].toString(),
          price: (map['price'] as num).toDouble(),
          costPrice: map['costPrice'] == null
              ? null
              : (map['costPrice'] as num).toDouble(),
          stock: (map['stock'] as num).toInt(),
          unit: (map['unit']?.toString().isNotEmpty ?? false)
              ? map['unit'].toString()
              : 'ອັນ',
          description: map['description']?.toString(),
          barcode: map['barcode']?.toString(),
          emoji: (map['emoji']?.toString().isNotEmpty ?? false)
              ? map['emoji'].toString()
              : '📦',
          imagePath: map['imagePath']?.toString(),
        ),
      );
    }

    for (final s in (data['sales'] as List<dynamic>)) {
      final map = s as Map<String, dynamic>;
      final items = <SaleItemModel>[];
      for (final i in (map['items'] as List<dynamic>)) {
        final itemMap = i as Map<String, dynamic>;
        items.add(
          SaleItemModel(
            productId: itemMap['productId'].toString(),
            productName: itemMap['productName'].toString(),
            qty: (itemMap['qty'] as num).toInt(),
            unitPrice: (itemMap['unitPrice'] as num).toDouble(),
            productEmoji: (itemMap['productEmoji']?.toString().isNotEmpty ?? false)
                ? itemMap['productEmoji'].toString()
                : '📦',
            productImagePath: itemMap['productImagePath']?.toString(),
          ),
        );
      }

      sales.add(
        SaleModel(
          id: map['id'].toString(),
          items: items,
          totalAmount: (map['totalAmount'] as num).toDouble(),
          paidAmount: (map['paidAmount'] as num).toDouble(),
          change: map['change'] == null
              ? ((map['paidAmount'] as num).toDouble() -
                  (map['totalAmount'] as num).toDouble())
              : (map['change'] as num).toDouble(),
          paymentMethod: map['paymentMethod'].toString(),
          createdAt: DateTime.tryParse(map['createdAt'].toString()) ??
              DateTime.now(),
          note: map['note']?.toString(),
        ),
      );
    }

    return BackupImportData(
      categories: categories,
      products: products,
      sales: sales,
    );
  }

  static Future<BackupValidationResult> inspectBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const BackupValidationResult(
          isValid: false,
          message: 'ບໍ່ພົບໄຟລ໌ backup',
        );
      }
      final content = await file.readAsString();
      return validateBackupJsonString(content);
    } catch (_) {
      return const BackupValidationResult(
        isValid: false,
        message: 'ອ່ານໄຟລ໌ backup ບໍ່ສຳເລັດ',
      );
    }
  }

  static Future<bool> importBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;
      final jsonStr = await file.readAsString();
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map<String, dynamic>) return false;

      final validation = validateBackupPayload(decoded);
      if (!validation.isValid) return false;

      final parsed = parseBackupPayload(decoded);
      await HiveService().replaceAllData(
        categories: parsed.categories,
        products: parsed.products,
        sales: parsed.sales,
      );
      return true;
    } catch (e) {
      debugPrint('Import error: $e');
      return false;
    }
  }

  static bool _hasText(dynamic value) {
    return value is String && value.trim().isNotEmpty;
  }

  static bool _isNumber(dynamic value) {
    return value is num;
  }
}
