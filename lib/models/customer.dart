import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 1)
class Customer extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String shopName;

  @HiveField(2)
  String contactPerson;

  @HiveField(3)
  String mobileNumber;

  @HiveField(4)
  String address;

  Customer({
    required this.id,
    required this.shopName,
    required this.contactPerson,
    required this.mobileNumber,
    required this.address,
  });
}
