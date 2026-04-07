import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/models/product_model.dart';
import 'package:sellappp/models/sale_model.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/screens/reports/reports_screen.dart';
import 'package:sellappp/services/report_analytics.dart';

class _IntegrationSaleProvider extends SaleProvider {
  @override
  List<SaleModel> get sales => [];

  @override
  double get todayRevenue => 300000;

  @override
  int get todaySalesCount => 15;

  @override
  Map<String, double> get weeklyRevenue =>
      {'26/3': 1, '27/3': 2, '28/3': 3, '29/3': 4, '30/3': 5, '31/3': 6, '1/4': 7};

  @override
  Map<String, double> get monthlyRevenue =>
      {'11/2025': 1, '12/2025': 1, '1/2026': 1, '2/2026': 1, '3/2026': 1, '4/2026': 1};

  @override
  List<TopSellingProductStat> get topSellingProducts => const [
        TopSellingProductStat(
          productId: 'p1',
          productName: 'Noodle',
          quantity: 99,
          revenue: 999999,
        ),
      ];

  @override
  double get totalProfit => 100000;
}

class _IntegrationProductProvider extends ProductProvider {
  @override
  List<ProductModel> get products => [
        ProductModel(
          id: 'p1',
          name: 'Noodle',
          categoryId: 'c1',
          price: 10000,
          stock: 1,
          unit: 'pack',
          emoji: '🍜',
        ),
      ];
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reports screen smoke integration', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>(
            create: (_) => _IntegrationSaleProvider(),
          ),
          ChangeNotifierProvider<ProductProvider>(
            create: (_) => _IntegrationProductProvider(),
          ),
        ],
        child: const MaterialApp(
          home: ReportsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Noodle'), findsOneWidget);
    expect(find.text('ສິນຄ້າຂາຍດີ'), findsOneWidget);
  });
}
