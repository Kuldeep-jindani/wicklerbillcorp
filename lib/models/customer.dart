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

  @HiveField(5)
  String? gstin;

  @HiveField(6)
  String? email;

  @HiveField(7)
  String? notes;

  @HiveField(8)
  String? country;

  @HiveField(9)
  String? state;

  @HiveField(10)
  String? city;

  Customer({
    required this.id,
    required this.shopName,
    required this.contactPerson,
    required this.mobileNumber,
    required this.address,
    this.gstin,
    this.email,
    this.notes,
    this.country,
    this.state,
    this.city,
  });
}
