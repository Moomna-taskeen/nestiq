import 'package:flutter/foundation.dart';
import 'property.dart';

enum BookingStatus { pending, confirmed, cancelled }

class Booking {
  final String id;
  final Property property;
  final DateTime visitDate;
  final BookingStatus status;

  const Booking({
    required this.id,
    required this.property,
    required this.visitDate,
    required this.status,
  });

  Booking copyWith({
    String? id,
    Property? property,
    DateTime? visitDate,
    BookingStatus? status,
  }) {
    return Booking(
      id: id ?? this.id,
      property: property ?? this.property,
      visitDate: visitDate ?? this.visitDate,
      status: status ?? this.status,
    );
  }
}
