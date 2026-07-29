import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/booking.dart';
import '../../models/guest.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  Guest? _selectedGuest;
  Room? _selectedRoom;
  DateTime _checkIn = DateTime.now();
  DateTime _checkOut = DateTime.now().add(const Duration(days: 1));
  bool _saving = false;

  int get _nights => _checkOut.difference(_checkIn).inDays.clamp(1, 9999);
  double get _total => (_selectedRoom?.pricePerNight ?? 0) * _nights;

  Future<void> _pickDate({required bool isCheckIn}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? _checkIn : _checkOut,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
        if (!_checkOut.isAfter(_checkIn)) {
          _checkOut = _checkIn.add(const Duration(days: 1));
        }
      } else {
        _checkOut = picked;
      }
    });
  }

  Future<void> _save() async {
    if (_selectedGuest == null || _selectedRoom == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a guest and a room')),
      );
      return;
    }
    setState(() => _saving = true);
    final firestore = context.read<FirestoreService>();
    final booking = Booking(
      id: const Uuid().v4(),
      guestId: _selectedGuest!.id,
      guestName: _selectedGuest!.name,
      roomId: _selectedRoom!.id,
      roomNumber: _selectedRoom!.roomNumber,
      checkInDate: _checkIn,
      checkOutDate: _checkOut,
      totalAmount: _total,
      status: BookingStatus.confirmed,
      createdAt: DateTime.now(),
    );
    await firestore.addBooking(booking);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final dateFmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('New Booking')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StreamBuilder<List<Guest>>(
              stream: firestore.streamGuests(),
              builder: (context, snapshot) {
                final guests = snapshot.data ?? [];
                return DropdownButtonFormField<Guest>(
                  value: _selectedGuest,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Select Guest', border: OutlineInputBorder()),
                  items: guests.map((g) => DropdownMenuItem(value: g, child: Text(g.name))).toList(),
                  onChanged: (v) => setState(() => _selectedGuest = v),
                  hint: guests.isEmpty ? const Text('Add a guest first') : const Text('Choose a guest'),
                );
              },
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Room>>(
              stream: firestore.streamRooms(),
              builder: (context, snapshot) {
                final rooms = (snapshot.data ?? []).where((r) => r.status == RoomStatus.available || r.id == _selectedRoom?.id).toList();
                return DropdownButtonFormField<Room>(
                  value: _selectedRoom,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Select Available Room', border: OutlineInputBorder()),
                  items: rooms.map((r) => DropdownMenuItem(value: r, child: Text('Room ${r.roomNumber} · ₹${r.pricePerNight.toStringAsFixed(0)}/night'))).toList(),
                  onChanged: (v) => setState(() => _selectedRoom = v),
                  hint: rooms.isEmpty ? const Text('No available rooms') : const Text('Choose a room'),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Check-in'),
                    subtitle: Text(dateFmt.format(_checkIn)),
                    trailing: const Icon(Icons.calendar_today, size: 18),
                    onTap: () => _pickDate(isCheckIn: true),
                  ),
                ),
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Check-out'),
                    subtitle: Text(dateFmt.format(_checkOut)),
                    trailing: const Icon(Icons.calendar_today, size: 18),
                    onTap: () => _pickDate(isCheckIn: false),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$_nights night(s)', style: Theme.of(context).textTheme.titleMedium),
                Text('Total: ₹${_total.toStringAsFixed(0)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
