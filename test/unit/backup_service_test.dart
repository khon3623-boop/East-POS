import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sellappp/services/backup_service.dart';

void main() {
  group('BackupService validation', () {
    test('accepts valid backup payload', () {
      final payload = {
        'schemaVersion': 1,
        'timestamp': DateTime(2026, 4, 1).toIso8601String(),
        'categories': [
          {
            'id': 'c1',
            'name': 'Drinks',
            'icon': '🥤',
            'colorHex': '#ffffff',
          },
        ],
        'products': [
          {
            'id': 'p1',
            'name': 'Water',
            'categoryId': 'c1',
            'price': 5000,
            'stock': 12,
            'unit': 'bottle',
            'emoji': '💧',
          },
        ],
        'sales': [
          {
            'id': 's1',
            'totalAmount': 10000,
            'paidAmount': 10000,
            'paymentMethod': 'cash',
            'createdAt': DateTime(2026, 4, 1).toIso8601String(),
            'items': [
              {
                'productId': 'p1',
                'productName': 'Water',
                'qty': 2,
                'unitPrice': 5000,
                'productEmoji': '💧',
              }
            ],
          },
        ],
      };

      final result = BackupService.validateBackupPayload(payload);
      expect(result.isValid, true);
      expect(result.categoriesCount, 1);
      expect(result.productsCount, 1);
      expect(result.salesCount, 1);
    });

    test('rejects malformed payload', () {
      final payload = {
        'categories': 'wrong',
      };

      final result = BackupService.validateBackupPayload(payload);
      expect(result.isValid, false);
    });

    test('validateBackupJsonString handles invalid json', () {
      final result = BackupService.validateBackupJsonString('{');
      expect(result.isValid, false);
    });

    test('parseBackupPayload converts entities', () {
      final payload = {
        'categories': [
          {'id': 'c1', 'name': 'Cat', 'icon': '📦', 'colorHex': '#000000'},
        ],
        'products': [
          {
            'id': 'p1',
            'name': 'Prod',
            'categoryId': 'c1',
            'price': 1000,
            'costPrice': 600,
            'stock': 5,
            'unit': 'item',
            'emoji': '📦',
          },
        ],
        'sales': [
          {
            'id': 's1',
            'totalAmount': 1000,
            'paidAmount': 1000,
            'change': 0,
            'paymentMethod': 'cash',
            'createdAt': DateTime(2026, 4, 1).toIso8601String(),
            'items': [
              {
                'productId': 'p1',
                'productName': 'Prod',
                'qty': 1,
                'unitPrice': 1000,
                'productEmoji': '📦',
              },
            ],
          },
        ],
      };

      final parsed = BackupService.parseBackupPayload(
        jsonDecode(jsonEncode(payload)) as Map<String, dynamic>,
      );
      expect(parsed.categories.length, 1);
      expect(parsed.products.length, 1);
      expect(parsed.sales.length, 1);
      expect(parsed.sales.first.items.length, 1);
    });
  });
}
