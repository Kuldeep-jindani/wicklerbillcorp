// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SellerProfileAdapter extends TypeAdapter<SellerProfile> {
  @override
  final int typeId = 0;

  @override
  SellerProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SellerProfile(
      businessName: fields[0] as String,
      address: fields[1] as String,
      mobileNumber: fields[2] as String,
      email: fields[3] as String?,
      logoPath: fields[4] as String?,
      currencySymbol: fields[5] as String,
      gstin: fields[6] as String?,
      defaultGstPercentage: fields[7] as double?,
      tagline: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SellerProfile obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.businessName)
      ..writeByte(1)
      ..write(obj.address)
      ..writeByte(2)
      ..write(obj.mobileNumber)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.logoPath)
      ..writeByte(5)
      ..write(obj.currencySymbol)
      ..writeByte(6)
      ..write(obj.gstin)
      ..writeByte(7)
      ..write(obj.defaultGstPercentage)
      ..writeByte(8)
      ..write(obj.tagline);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SellerProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
