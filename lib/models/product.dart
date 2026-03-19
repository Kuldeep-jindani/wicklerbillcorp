import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 2)
class Product extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double defaultUnitPrice;

  @HiveField(3)
  double? gstPercentage;

  @HiveField(4)
  String? hsnSac;

  @HiveField(5)
  String? description;

  @HiveField(6)
  String? unit;

  Product({
    required this.id,
    required this.name,
    required this.defaultUnitPrice,
    this.gstPercentage,
    this.hsnSac,
    this.description,
    this.unit,
  });
}
