// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuotationAdapter extends TypeAdapter<Quotation> {
  @override
  final int typeId = 3;

  @override
  Quotation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Quotation(
      id: fields[0] as String,
      quotationNumber: fields[1] as String,
      customerName: fields[2] as String,
      customerShopName: fields[3] as String,
      date: fields[4] as DateTime,
      items: (fields[5] as List).cast<QuotationItem>(),
      subTotal: fields[6] as double,
      discountAmount: fields[7] as double,
      finalTotal: fields[8] as double,
      notes: fields[9] as String?,
      validityDays: fields[10] as int,
      totalGstAmount: fields[11] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Quotation obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.quotationNumber)
      ..writeByte(2)
      ..write(obj.customerName)
      ..writeByte(3)
      ..write(obj.customerShopName)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.items)
      ..writeByte(6)
      ..write(obj.subTotal)
      ..writeByte(7)
      ..write(obj.discountAmount)
      ..writeByte(8)
      ..write(obj.finalTotal)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.validityDays)
      ..writeByte(11)
      ..write(obj.totalGstAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuotationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
