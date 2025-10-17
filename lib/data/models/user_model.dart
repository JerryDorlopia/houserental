import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String email;
  
  @HiveField(2)
  final String firstName;
  
  @HiveField(3)
  final String lastName;
  
  @HiveField(4)
  final String phone;
  
  @HiveField(5)
  bool isEmailVerified;
  
  @HiveField(6)
  final String userType; // 'tenant' or 'landlord'
  
  @HiveField(7)
  final DateTime createdAt;
  
  @HiveField(8)
  DateTime updatedAt;
  
  @HiveField(9)
  String password; // Add password field for authentication

  UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.userType,
    required this.password, // Add to constructor
    this.isEmailVerified = false,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  String get fullName => '$firstName $lastName';

  // Helper method to update email verification status
  void verifyEmail() {
    isEmailVerified = true;
    updatedAt = DateTime.now();
  }

  // Helper method to update password
  void updatePassword(String newPassword) {
    password = newPassword;
    updatedAt = DateTime.now();
  }
}