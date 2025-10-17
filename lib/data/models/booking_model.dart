import 'package:hive/hive.dart';

part 'booking_model.g.dart';

@HiveType(typeId: 2)
class BookingModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String tenantId;
  
  @HiveField(2)
  final String propertyId;
  
  @HiveField(3)
  final DateTime bookingDate;
  
  @HiveField(4)
  final DateTime moveInDate;
  
  @HiveField(5)
  final int durationMonths;
  
  @HiveField(6)
  final double totalAmount;
  
  @HiveField(7)
  final String status; // 'pending', 'approved', 'rejected', 'cancelled'
  
  @HiveField(8)
  final String? landlordNotes;

  BookingModel({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.bookingDate,
    required this.moveInDate,
    required this.durationMonths,
    required this.totalAmount,
    this.status = 'pending',
    this.landlordNotes,
  });
}