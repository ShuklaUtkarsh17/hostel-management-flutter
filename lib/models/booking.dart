import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus { confirmed, checkedIn, checkedOut, cancelled }

class Booking {
  final String id;
  final String guestId;
  final String guestName;
  final String roomId;
  final String roomNumber;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final double totalAmount;
  final BookingStatus status;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.guestId,
    required this.guestName,
    required this.roomId,
    required this.roomNumber,
    required this.checkInDate,
    required this.checkOutDate,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  int get nights => checkOutDate.difference(checkInDate).inDays.clamp(1, 9999);

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      guestId: map['guestId'] ?? '',
      guestName: map['guestName'] ?? '',
      roomId: map['roomId'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      checkInDate: (map['checkInDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkOutDate: (map['checkOutDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.confirmed,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'guestId': guestId,
      'guestName': guestName,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'checkOutDate': Timestamp.fromDate(checkOutDate),
      'totalAmount': totalAmount,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Booking copyWith({
    DateTime? checkInDate,
    DateTime? checkOutDate,
    double? totalAmount,
    BookingStatus? status,
  }) {
    return Booking(
      id: id,
      guestId: guestId,
      guestName: guestName,
      roomId: roomId,
      roomNumber: roomNumber,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
