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

  Product({
    required this.id,
    required this.name,
    required this.defaultUnitPrice,
  });
}
