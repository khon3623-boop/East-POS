import 'package:sellappp/models/sale_item_model.dart';

class SaleEditResult {
  final List<SaleItemModel> items;
  final double totalAmount;
  final double paidAmount;
  final String paymentMethod;
  final double deltaAmount;
  final String changeSummary;

  const SaleEditResult({
    required this.items,
    required this.totalAmount,
    required this.paidAmount,
    required this.paymentMethod,
    required this.deltaAmount,
    required this.changeSummary,
  });
}
