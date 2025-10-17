// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PropertyModelAdapter extends TypeAdapter<PropertyModel> {
  @override
  final int typeId = 1;

  @override
  PropertyModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyModel(
      id: fields[0] as String,
      landlordId: fields[1] as String,
      title: fields[2] as String,
      description: fields[3] as String,
      price: fields[4] as double,
      propertyType: fields[5] as String,
      location: fields[6] as String,
      bedrooms: fields[7] as int,
      bathrooms: fields[8] as int,
      area: fields[9] as double,
      amenities: (fields[10] as List).cast<String>(),
      images: (fields[11] as List).cast<String>(),
      isFurnished: fields[12] as bool,
      isAvailable: fields[13] as bool,
      availableFrom: fields[14] as DateTime,
      createdAt: fields[15] as DateTime,
      contactPhone: fields[16] as String,
      latitude: fields[17] as double,
      longitude: fields[18] as double,
    );
  }

  @override
  void write(BinaryWriter writer, PropertyModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.landlordId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.propertyType)
      ..writeByte(6)
      ..write(obj.location)
      ..writeByte(7)
      ..write(obj.bedrooms)
      ..writeByte(8)
      ..write(obj.bathrooms)
      ..writeByte(9)
      ..write(obj.area)
      ..writeByte(10)
      ..write(obj.amenities)
      ..writeByte(11)
      ..write(obj.images)
      ..writeByte(12)
      ..write(obj.isFurnished)
      ..writeByte(13)
      ..write(obj.isAvailable)
      ..writeByte(14)
      ..write(obj.availableFrom)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.contactPhone)
      ..writeByte(17)
      ..write(obj.latitude)
      ..writeByte(18)
      ..write(obj.longitude);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
