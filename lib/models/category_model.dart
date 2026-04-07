import 'package:hive/hive.dart';
import 'package:sellappp/core/app_constants.dart';

part 'category_model.g.dart';

@HiveType(typeId: AppConstants.categoryTypeId)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String icon;

  @HiveField(3)
  String colorHex;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
  });
}
