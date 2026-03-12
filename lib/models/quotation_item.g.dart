// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuotationItemAdapter extends TypeAdapter<QuotationItem> {
  @override
  final int typeId = 4;

  @override
  QuotationItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuotationItem(
      productId: fields[0] as String,
      productName: fields[1] as String,
      unitPrice: fields[2] as double,
      quantity: fields[3] as int,
    )..lineTotal = fields[4] as double;
  }

  @override
  void write(BinaryWriter writer, QuotationItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.unitPrice)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.lineTotal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuotationItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
