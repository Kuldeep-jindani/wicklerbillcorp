import 'package:hive/hive.dart';

part 'seller_profile.g.dart';

@HiveType(typeId: 0)
class SellerProfile extends HiveObject {
  @HiveField(0)
  String businessName;

  @HiveField(1)
  String address;

  @HiveField(2)
  String mobileNumber;

  @HiveField(3)
  String? email;

  @HiveField(4)
  String? logoPath;

  @HiveField(5)
  String currencySymbol;

  SellerProfile({
    required this.businessName,
    required this.address,
    required this.mobileNumber,
    this.email,
    this.logoPath,
    this.currencySymbol = '₹',
  });
}
