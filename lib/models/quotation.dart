import 'package:hive/hive.dart';
import 'quotation_item.dart';

part 'quotation.g.dart';

@HiveType(typeId: 3)
class Quotation extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String quotationNumber;

  @HiveField(2)
  String customerName;

  @HiveField(3)
  String customerShopName;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  List<QuotationItem> items;

  @HiveField(6)
  double subTotal;

  @HiveField(7)
  double discountAmount;

  @HiveField(8)
  double finalTotal;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  int validityDays;

  @HiveField(11)
  double totalGstAmount;

  Quotation({
    required this.id,
    required this.quotationNumber,
    required this.customerName,
    required this.customerShopName,
    required this.date,
    required this.items,
    required this.subTotal,
    required this.discountAmount,
    required this.finalTotal,
    this.notes,
    this.validityDays = 7,
    this.totalGstAmount = 0.0,
  });
}
