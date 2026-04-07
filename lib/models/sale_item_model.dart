import 'package:hive/hive.dart';
import 'package:sellappp/core/app_constants.dart';

part 'sale_item_model.g.dart';

@HiveType(typeId: AppConstants.saleItemTypeId)
class SaleItemModel extends HiveObject {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  int qty;

  @HiveField(3)
  double unitPrice;

  @HiveField(4)
  String productEmoji;

  @HiveField(5)
  String? productImagePath;

  SaleItemModel({
    required this.productId,
    required this.productName,
    required this.qty,
    required this.unitPrice,
    required this.productEmoji,
    this.productImagePath,
  });

  double get subtotal => unitPrice * qty;
}
