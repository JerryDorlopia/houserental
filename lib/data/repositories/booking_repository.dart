import '../models/booking_model.dart';
import '../../core/database/hive_database.dart';

class BookingRepository {
  Future<void> addBooking(BookingModel booking) async {
    await HiveDatabase.bookingsBox.put(booking.id, booking);
  }

  Future<List<BookingModel>> getUserBookings(String userId) async {
    return HiveDatabase.bookingsBox.values
        .where((booking) => booking.tenantId == userId)
        .toList();
  }

  Future<List<BookingModel>> getLandlordBookings(String landlordId) async {
    // In a real app, you would join with properties table
    // For demo, we'll return all bookings
    return HiveDatabase.bookingsBox.values.toList();
  }

  Future<void> updateBookingStatus(String bookingId, String status, {String? notes}) async {
    final booking = HiveDatabase.bookingsBox.get(bookingId);
    if (booking != null) {
      final updatedBooking = BookingModel(
        id: booking.id,
        tenantId: booking.tenantId,
        propertyId: booking.propertyId,
        bookingDate: booking.bookingDate,
        moveInDate: booking.moveInDate,
        durationMonths: booking.durationMonths,
        totalAmount: booking.totalAmount,
        status: status,
        landlordNotes: notes,
      );
      await HiveDatabase.bookingsBox.put(bookingId, updatedBooking);
    }
  }

  Future<List<BookingModel>> getPropertyBookings(String propertyId) async {
    return HiveDatabase.bookingsBox.values
        .where((booking) => booking.propertyId == propertyId)
        .toList();
  }
}