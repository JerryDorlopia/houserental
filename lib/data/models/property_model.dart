import 'package:hive/hive.dart';

part 'property_model.g.dart';

@HiveType(typeId: 1)
class PropertyModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String landlordId;
  
  @HiveField(2)
  final String title;
  
  @HiveField(3)
  final String description;
  
  @HiveField(4)
  final double price;
  
  @HiveField(5)
  final String propertyType;
  
  @HiveField(6)
  final String location;
  
  @HiveField(7)
  final int bedrooms;
  
  @HiveField(8)
  final int bathrooms;
  
  @HiveField(9)
  final double area;
  
  @HiveField(10)
  final List<String> amenities;
  
  @HiveField(11)
  final List<String> images;
  
  @HiveField(12)
  final bool isFurnished;
  
  @HiveField(13)
  final bool isAvailable;
  
  @HiveField(14)
  final DateTime availableFrom;
  
  @HiveField(15)
  final DateTime createdAt;
  
  @HiveField(16)
  final String contactPhone;
  
  @HiveField(17)
  final double latitude;
  
  @HiveField(18)
  final double longitude;

  PropertyModel({
    required this.id,
    required this.landlordId,
    required this.title,
    required this.description,
    required this.price,
    required this.propertyType,
    required this.location,
    required this.bedrooms,
    required this.bathrooms,
    required this.area,
    required this.amenities,
    required this.images,
    required this.isFurnished,
    this.isAvailable = true,
    required this.availableFrom,
    required this.createdAt,
    required this.contactPhone,
    required this.latitude,
    required this.longitude,
  });
}