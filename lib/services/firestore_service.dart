import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/guest.dart';
import '../models/room.dart';
import '../models/booking.dart';

/// Central data-access layer. Keeping all Firestore calls here means the UI
/// layer never talks to Firestore directly, which makes the app easier to
/// test and to migrate later if you ever swap backends.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _guests => _db.collection('guests');
  CollectionReference get _rooms => _db.collection('rooms');
  CollectionReference get _bookings => _db.collection('bookings');

  // ---------------- GUESTS ----------------

  Stream<List<Guest>> streamGuests() {
    return _guests.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => Guest.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> addGuest(Guest guest) => _guests.doc(guest.id).set(guest.toMap());

  Future<void> updateGuest(Guest guest) => _guests.doc(guest.id).update(guest.toMap());

  Future<void> deleteGuest(String id) => _guests.doc(id).delete();

  // ---------------- ROOMS ----------------

  Stream<List<Room>> streamRooms() {
    return _rooms.orderBy('roomNumber').snapshots().map(
          (snap) => snap.docs
              .map((d) => Room.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> addRoom(Room room) => _rooms.doc(room.id).set(room.toMap());

  Future<void> updateRoom(Room room) => _rooms.doc(room.id).update(room.toMap());

  Future<void> deleteRoom(String id) => _rooms.doc(id).delete();

  // ---------------- BOOKINGS ----------------

  Stream<List<Booking>> streamBookings() {
    return _bookings.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => Booking.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> addBooking(Booking booking) async {
    final batch = _db.batch();
    batch.set(_bookings.doc(booking.id), booking.toMap());
    // Mark the room occupied whenever a booking is created as checked-in/confirmed.
    batch.update(_rooms.doc(booking.roomId), {'status': RoomStatus.occupied.name});
    await batch.commit();
  }

  Future<void> updateBookingStatus(Booking booking, BookingStatus newStatus) async {
    final batch = _db.batch();
    batch.update(_bookings.doc(booking.id), {'status': newStatus.name});
    if (newStatus == BookingStatus.checkedOut || newStatus == BookingStatus.cancelled) {
      batch.update(_rooms.doc(booking.roomId), {'status': RoomStatus.available.name});
    } else if (newStatus == BookingStatus.checkedIn) {
      batch.update(_rooms.doc(booking.roomId), {'status': RoomStatus.occupied.name});
    }
    await batch.commit();
  }

  Future<void> deleteBooking(Booking booking) async {
    final batch = _db.batch();
    batch.delete(_bookings.doc(booking.id));
    batch.update(_rooms.doc(booking.roomId), {'status': RoomStatus.available.name});
    await batch.commit();
  }

  // ---------------- REPORTS ----------------

  /// Simple aggregate reporting done client-side. Fine for hostel-scale data;
  /// for very large datasets you'd move this to a Cloud Function.
  Future<Map<String, dynamic>> getDashboardStats() async {
    final guestsSnap = await _guests.get();
    final roomsSnap = await _rooms.get();
    final bookingsSnap = await _bookings.get();

    final rooms = roomsSnap.docs
        .map((d) => Room.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
    final bookings = bookingsSnap.docs
        .map((d) => Booking.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();

    final occupied = rooms.where((r) => r.status == RoomStatus.occupied).length;
    final revenue = bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, b) => sum + b.totalAmount);

    return {
      'totalGuests': guestsSnap.docs.length,
      'totalRooms': rooms.length,
      'occupiedRooms': occupied,
      'availableRooms': rooms.length - occupied,
      'totalBookings': bookings.length,
      'totalRevenue': revenue,
    };
  }
}
