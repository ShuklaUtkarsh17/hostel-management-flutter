import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/booking.dart';
import '../../services/firestore_service.dart';
import 'booking_form_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  Color _statusColor(BookingStatus s) {
    switch (s) {
      case BookingStatus.confirmed:
        return Colors.blue;
      case BookingStatus.checkedIn:
        return Colors.green;
      case BookingStatus.checkedOut:
        return Colors.grey;
      case BookingStatus.cancelled:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final dateFmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BookingFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('New Booking'),
      ),
      body: StreamBuilder<List<Booking>>(
        stream: firestore.streamBookings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final bookings = snapshot.data ?? [];
          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_note_outlined, size: 72, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 12),
                  const Text('No bookings yet'),
                  const Text('Tap "New Booking" to check in a guest.'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 90, top: 8),
            itemCount: bookings.length,
            itemBuilder: (context, i) {
              final b = bookings[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _statusColor(b.status).withOpacity(0.15),
                    child: Icon(Icons.bed, color: _statusColor(b.status)),
                  ),
                  title: Text('${b.guestName} · Room ${b.roomNumber}'),
                  subtitle: Text('${dateFmt.format(b.checkInDate)} → ${dateFmt.format(b.checkOutDate)}  (${b.nights}n)\n₹${b.totalAmount.toStringAsFixed(0)}'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      switch (value) {
                        case 'checkin':
                          await firestore.updateBookingStatus(b, BookingStatus.checkedIn);
                          break;
                        case 'checkout':
                          await firestore.updateBookingStatus(b, BookingStatus.checkedOut);
                          break;
                        case 'cancel':
                          await firestore.updateBookingStatus(b, BookingStatus.cancelled);
                          break;
                        case 'delete':
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete booking?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirm == true) await firestore.deleteBooking(b);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      if (b.status == BookingStatus.confirmed)
                        const PopupMenuItem(value: 'checkin', child: ListTile(leading: Icon(Icons.login), title: Text('Check In'))),
                      if (b.status == BookingStatus.checkedIn)
                        const PopupMenuItem(value: 'checkout', child: ListTile(leading: Icon(Icons.logout), title: Text('Check Out'))),
                      if (b.status != BookingStatus.cancelled && b.status != BookingStatus.checkedOut)
                        const PopupMenuItem(value: 'cancel', child: ListTile(leading: Icon(Icons.cancel_outlined), title: Text('Cancel'))),
                      const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete'))),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
