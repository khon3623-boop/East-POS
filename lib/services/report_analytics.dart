import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_model.dart';

class TopSellingProductStat {
  final String productId;
  final String productName;
  final int quantity;
  final double revenue;

  const TopSellingProductStat({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.revenue,
  });
}

class ReportAnalytics {
  static Map<String, double> revenueByDay(
    List<SaleModel> sales, {
    required DateTime now,
    int days = 7,
  }) {
    final normalizedNow = DateTime(now.year, now.month, now.day);
    final start = normalizedNow.subtract(Duration(days: days - 1));
    final daily = <DateTime, double>{};

    for (var i = 0; i < days; i++) {
      final date = start.add(Duration(days: i));
      daily[date] = 0;
    }

    for (final sale in sales) {
      final date = DateTime(
        sale.createdAt.year,
        sale.createdAt.month,
        sale.createdAt.day,
      );
      if (!date.isBefore(start) && !date.isAfter(normalizedNow)) {
        daily[date] = (daily[date] ?? 0) + sale.totalAmount;
      }
    }

    final result = <String, double>{};
    final sortedDates = daily.keys.toList()..sort();
    for (final date in sortedDates) {
      result['${date.day}/${date.month}'] = daily[date] ?? 0;
    }
    return result;
  }

  static Map<String, double> revenueByMonth(
    List<SaleModel> sales, {
    required DateTime now,
    int months = 6,
  }) {
    final monthly = <DateTime, double>{};
    final currentMonth = DateTime(now.year, now.month);
    final startMonth = DateTime(now.year, now.month - (months - 1));

    for (var i = 0; i < months; i++) {
      final month = DateTime(startMonth.year, startMonth.month + i);
      monthly[month] = 0;
    }

    for (final sale in sales) {
      final month = DateTime(sale.createdAt.year, sale.createdAt.month);
      if (!month.isBefore(startMonth) && !month.isAfter(currentMonth)) {
        monthly[month] = (monthly[month] ?? 0) + sale.totalAmount;
      }
    }

    final result = <String, double>{};
    final keys = monthly.keys.toList()..sort();
    for (final month in keys) {
      result['${month.month}/${month.year}'] = monthly[month] ?? 0;
    }
    return result;
  }

  static List<TopSellingProductStat> topSellingProducts(
    List<SaleModel> sales, {
    int limit = 10,
  }) {
    final map = <String, TopSellingProductStat>{};
    for (final sale in sales) {
      for (final item in sale.items) {
        final existing = map[item.productId];
        if (existing == null) {
          map[item.productId] = TopSellingProductStat(
            productId: item.productId,
            productName: item.productName,
            quantity: item.qty,
            revenue: item.qty * item.unitPrice,
          );
        } else {
          map[item.productId] = TopSellingProductStat(
            productId: existing.productId,
            productName: existing.productName,
            quantity: existing.quantity + item.qty,
            revenue: existing.revenue + (item.qty * item.unitPrice),
          );
        }
      }
    }

    final list = map.values.toList()
      ..sort((a, b) {
        final qtyCompare = b.quantity.compareTo(a.quantity);
        if (qtyCompare != 0) return qtyCompare;
        return b.revenue.compareTo(a.revenue);
      });
    return list.take(limit).toList();
  }

  static double totalProfit(
    List<SaleModel> sales,
    List<ProductModel> products,
  ) {
    final costMap = <String, double>{};
    for (final product in products) {
      costMap[product.id] = product.costPrice ?? 0;
    }

    var profit = 0.0;
    for (final sale in sales) {
      for (final item in sale.items) {
        final cost = costMap[item.productId] ?? 0;
        profit += (item.unitPrice - cost) * item.qty;
      }
    }
    return profit;
  }
}
