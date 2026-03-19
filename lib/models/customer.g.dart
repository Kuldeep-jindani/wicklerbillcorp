// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomerAdapter extends TypeAdapter<Customer> {
  @override
  final int typeId = 1;

  @override
  Customer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Customer(
      id: fields[0] as String,
      shopName: fields[1] as String,
      contactPerson: fields[2] as String,
      mobileNumber: fields[3] as String,
      address: fields[4] as String,
      gstin: fields[5] as String?,
      email: fields[6] as String?,
      notes: fields[7] as String?,
      country: fields[8] as String?,
      state: fields[9] as String?,
      city: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Customer obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shopName)
      ..writeByte(2)
      ..write(obj.contactPerson)
      ..writeByte(3)
      ..write(obj.mobileNumber)
      ..writeByte(4)
      ..write(obj.address)
      ..writeByte(5)
      ..write(obj.gstin)
      ..writeByte(6)
      ..write(obj.email)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.country)
      ..writeByte(9)
      ..write(obj.state)
      ..writeByte(10)
      ..write(obj.city);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
