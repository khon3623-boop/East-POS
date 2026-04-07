import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/screens/reports/reports_screen.dart';
import 'package:sellappp/services/report_analytics.dart';

class _FakeSaleProvider extends SaleProvider {
  @override
  List<SaleModel> get sales => [];

  @override
  double get todayRevenue => 120000;

  @override
  int get todaySalesCount => 8;

  @override
  Map<String, double> get weeklyRevenue => {
        '26/3': 20000,
        '27/3': 40000,
        '28/3': 30000,
        '29/3': 50000,
        '30/3': 45000,
        '31/3': 70000,
        '1/4': 120000,
      };

  @override
  Map<String, double> get monthlyRevenue => {
        '11/2025': 220000,
        '12/2025': 320000,
        '1/2026': 480000,
        '2/2026': 510000,
        '3/2026': 620000,
        '4/2026': 120000,
      };

  @override
  List<TopSellingProductStat> get topSellingProducts => const [
        TopSellingProductStat(
          productId: 'p1',
          productName: 'ກາເຟ',
          quantity: 80,
          revenue: 800000,
        ),
      ];

  @override
  double get totalProfit => 320000;
}

class _FakeProductProvider extends ProductProvider {
  @override
  List<ProductModel> get products => [
        ProductModel(
          id: 'p1',
          name: 'ກາເຟ',
          categoryId: 'c1',
          price: 10000,
          stock: 10,
          unit: 'cup',
          emoji: '☕',
        ),
      ];
}

void main() {
  testWidgets('Reports dashboard renders detailed sections', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>(create: (_) => _FakeSaleProvider()),
          ChangeNotifierProvider<ProductProvider>(create: (_) => _FakeProductProvider()),
        ],
        child: const MaterialApp(
          home: ReportsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('ວັນນີ້'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ສິນຄ້າຂາຍດີ'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('ສິນຄ້າຂາຍດີ'), findsOneWidget);
    expect(find.text('ກາເຟ'), findsOneWidget);
  });
}
