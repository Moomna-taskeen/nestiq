import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/property.dart';

final bookingsProvider = AsyncNotifierProvider<BookingsNotifier, List<Booking>>(() {
  return BookingsNotifier();
});

class BookingsNotifier extends AsyncNotifier<List<Booking>> {
  @override
  Future<List<Booking>> build() async {
    return _fetchBookings();
  }

  Future<List<Booking>> _fetchBookings() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    return [
      Booking(
        id: 'b1', 
        property: Property.mocks[0], 
        visitDate: DateTime.now().add(const Duration(days: 2)), 
        status: BookingStatus.confirmed
      ),
      Booking(
        id: 'b2', 
        property: Property.mocks[1], 
        visitDate: DateTime.now().add(const Duration(days: 5)), 
        status: BookingStatus.pending
      ),
    ];
  }

  Future<void> cancelBooking(String id) async {
     state = const AsyncLoading();
     await Future.delayed(const Duration(seconds: 1)); // POST /api/bookings/cancel mapping
     final current = await _fetchBookings(); 
     final updated = current.map((b) => b.id == id ? b.copyWith(status: BookingStatus.cancelled) : b).toList();
     state = AsyncData(updated);
  }
}
