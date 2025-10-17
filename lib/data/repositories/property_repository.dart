import '../models/property_model.dart';
import '../models/booking_model.dart';
import '../../core/database/hive_database.dart';

class PropertyRepository {
  Future<List<PropertyModel>> getProperties() async {
    return HiveDatabase.propertiesBox.values
        .where((property) => property.isAvailable)
        .toList();
  }

  Future<List<PropertyModel>> searchProperties({
    String? query,
    String? location,
    double? minPrice,
    double? maxPrice,
    String? propertyType,
    int? minBedrooms,
    int? minBathrooms,
    bool? furnished,
  }) async {
    var properties = HiveDatabase.propertiesBox.values.where((property) => property.isAvailable);

    if (query != null && query.isNotEmpty) {
      properties = properties.where((property) =>
          property.title.toLowerCase().contains(query.toLowerCase()) ||
          property.description.toLowerCase().contains(query.toLowerCase()));
    }

    if (location != null && location.isNotEmpty) {
      properties = properties.where((property) =>
          property.location.toLowerCase().contains(location.toLowerCase()));
    }

    if (minPrice != null) {
      properties = properties.where((property) => property.price >= minPrice);
    }

    if (maxPrice != null) {
      properties = properties.where((property) => property.price <= maxPrice);
    }

    if (propertyType != null && propertyType.isNotEmpty) {
      properties = properties.where((property) => property.propertyType == propertyType);
    }

    if (minBedrooms != null) {
      properties = properties.where((property) => property.bedrooms >= minBedrooms);
    }

    if (minBathrooms != null) {
      properties = properties.where((property) => property.bathrooms >= minBathrooms);
    }

    if (furnished != null) {
      properties = properties.where((property) => property.isFurnished == furnished);
    }

    return properties.toList();
  }

  Future<void> addProperty(PropertyModel property) async {
    await HiveDatabase.propertiesBox.put(property.id, property);
  }

  Future<void> updateProperty(PropertyModel property) async {
    await HiveDatabase.propertiesBox.put(property.id, property);
  }

  Future<void> deleteProperty(String propertyId) async {
    await HiveDatabase.propertiesBox.delete(propertyId);
  }

  Future<List<PropertyModel>> getLandlordProperties(String landlordId) async {
    return HiveDatabase.propertiesBox.values
        .where((property) => property.landlordId == landlordId)
        .toList();
  }

  Future<PropertyModel?> getProperty(String propertyId) async {
    return HiveDatabase.propertiesBox.get(propertyId);
  }
}