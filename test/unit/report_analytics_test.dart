import 'package:flutter_test/flutter_test.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_item_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/services/report_analytics.dart';

void main() {
  group('ReportAnalytics', () {
    final sales = [
      SaleModel(
        id: 's1',
        items: [
          SaleItemModel(
            productId: 'p1',
            productName: 'Coffee',
            qty: 2,
            unitPrice: 10000,
            productEmoji: '☕',
          ),
        ],
        totalAmount: 20000,
        paidAmount: 20000,
        change: 0,
        paymentMethod: 'cash',
        createdAt: DateTime(2026, 3, 20),
      ),
      SaleModel(
        id: 's2',
        items: [
          SaleItemModel(
            productId: 'p1',
            productName: 'Coffee',
            qty: 1,
            unitPrice: 10000,
            productEmoji: '☕',
          ),
          SaleItemModel(
            productId: 'p2',
            productName: 'Cake',
            qty: 3,
            unitPrice: 7000,
            productEmoji: '🍰',
          ),
        ],
        totalAmount: 31000,
        paidAmount: 31000,
        change: 0,
        paymentMethod: 'cash',
        createdAt: DateTime(2026, 4, 1),
      ),
    ];

    test('topSellingProducts sorts by quantity then revenue', () {
      final result = ReportAnalytics.topSellingProducts(sales, limit: 5);
      expect(result.first.productId, 'p1');
      expect(result.first.quantity, 3);
      expect(result[1].productId, 'p2');
      expect(result[1].quantity, 3);
    });

    test('totalProfit computes from product cost', () {
      final products = [
        ProductModel(
          id: 'p1',
          name: 'Coffee',
          categoryId: 'c1',
          price: 10000,
          stock: 10,
          unit: 'cup',
          emoji: '☕',
          costPrice: 6000,
        ),
        ProductModel(
          id: 'p2',
          name: 'Cake',
          categoryId: 'c1',
          price: 7000,
          stock: 10,
          unit: 'piece',
          emoji: '🍰',
          costPrice: 3000,
        ),
      ];

      final profit = ReportAnalytics.totalProfit(sales, products);
      expect(profit, 24000);
    });

    test('revenueByMonth contains recent months and sums correctly', () {
      final map = ReportAnalytics.revenueByMonth(
        sales,
        now: DateTime(2026, 4, 5),
        months: 2,
      );
      expect(map['3/2026'], 20000);
      expect(map['4/2026'], 31000);
    });
  });
}
