import 'package:hive/hive.dart';
import 'package:sellappp/core/app_constants.dart';

part 'product_model.g.dart';

@HiveType(typeId: AppConstants.productTypeId)
class ProductModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String categoryId;

  @HiveField(3)
  double price;

  @HiveField(4)
  int stock;

  @HiveField(5)
  String unit;

  @HiveField(6)
  String emoji;

  @HiveField(7)
  String? description;

  @HiveField(8)
  double? costPrice;

  @HiveField(9)
  String? imagePath;

  @HiveField(10)
  String? barcode;

  ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    required this.stock,
    required this.unit,
    required this.emoji,
    this.description,
    this.costPrice,
    this.imagePath,
    this.barcode,
  });
}
