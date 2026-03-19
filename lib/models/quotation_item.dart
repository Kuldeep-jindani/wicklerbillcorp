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

  @HiveField(5)
  double gstPercentage;

  @HiveField(6)
  double gstAmount;

  @HiveField(7)
  String? hsnSac;

  @HiveField(8)
  String? description;

  @HiveField(9)
  String? unit;

  QuotationItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.gstPercentage = 0.0,
    this.hsnSac,
    this.description,
    this.unit,
  })  : gstAmount = (unitPrice * quantity * (gstPercentage / 100)),
        lineTotal = (unitPrice * quantity) + (unitPrice * quantity * (gstPercentage / 100));
}
