import 'package:hive/hive.dart';

part 'quotation_item.g.dart';

@HiveType(typeId: 4)
class QuotationItem extends HiveObject {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  double unitPrice;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  double lineTotal;

  QuotationItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  }) : lineTotal = unitPrice * quantity;
}
