import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:typed_data';
import '../../data/models/user_model.dart';
import '../../data/models/property_model.dart';
import '../../data/models/booking_model.dart';

class HiveDatabase {
  static Future<void> init() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocumentDir.path);
    
    // Register adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(PropertyModelAdapter());
    Hive.registerAdapter(BookingModelAdapter());
    
    // Register Uint8List adapter (Hive has built-in support for Uint8List)
    
    await Hive.openBox<UserModel>('users');
    await Hive.openBox<PropertyModel>('properties');
    await Hive.openBox<BookingModel>('bookings');
    await Hive.openBox('auth');
  }

  static Box<UserModel> get usersBox => Hive.box<UserModel>('users');
  static Box<PropertyModel> get propertiesBox => Hive.box<PropertyModel>('properties');
  static Box<BookingModel> get bookingsBox => Hive.box<BookingModel>('bookings');
  static Box get authBox => Hive.box('auth');
}