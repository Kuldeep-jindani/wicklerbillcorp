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
      gstPercentage: fields[5] as double,
      hsnSac: fields[7] as String?,
      description: fields[8] as String?,
      unit: fields[9] as String?,
    )
      ..lineTotal = fields[4] as double
      ..gstAmount = fields[6] as double;
  }

  @override
  void write(BinaryWriter writer, QuotationItem obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.unitPrice)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.lineTotal)
      ..writeByte(5)
      ..write(obj.gstPercentage)
      ..writeByte(6)
      ..write(obj.gstAmount)
      ..writeByte(7)
      ..write(obj.hsnSac)
      ..writeByte(8)
      ..write(obj.description)
      ..writeByte(9)
      ..write(obj.unit);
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
