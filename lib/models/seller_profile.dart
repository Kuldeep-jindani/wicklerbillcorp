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

  @HiveField(6)
  String? gstin;

  @HiveField(7)
  double? defaultGstPercentage;

  @HiveField(8)
  String? tagline;

  SellerProfile({
    required this.businessName,
    required this.address,
    required this.mobileNumber,
    this.email,
    this.logoPath,
    this.currencySymbol = '₹',
    this.gstin,
    this.defaultGstPercentage,
    this.tagline,
  });
}
