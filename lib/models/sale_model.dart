import 'package:hive/hive.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/models/sale_item_model.dart';

part 'sale_model.g.dart';

@HiveType(typeId: AppConstants.saleTypeId)
class SaleModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  List<SaleItemModel> items;

  @HiveField(2)
  double totalAmount;

  @HiveField(3)
  double paidAmount;

  @HiveField(4)
  double change;

  @HiveField(5)
  String paymentMethod;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  String? note;

  SaleModel({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.paidAmount,
    required this.change,
    required this.paymentMethod,
    required this.createdAt,
    this.note,
  });
}
