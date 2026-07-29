import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';
import 'room_form_screen.dart';

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  Color _statusColor(RoomStatus s, BuildContext context) {
    switch (s) {
      case RoomStatus.available:
        return Colors.green;
      case RoomStatus.occupied:
        return Colors.orange;
      case RoomStatus.maintenance:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const RoomFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Add Room'),
      ),
      body: StreamBuilder<List<Room>>(
        stream: firestore.streamRooms(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final rooms = snapshot.data ?? [];
          if (rooms.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.meeting_room_outlined,
                      size: 72, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 12),
                  const Text('No rooms yet'),
                  const Text('Tap "Add Room" to set up your first room.'),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: rooms.length,
            itemBuilder: (context, i) {
              final room = rooms[i];
              return Card(
                child: InkWell(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => RoomFormScreen(room: room))),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Room ${room.roomNumber}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.only(left: 4),
                              decoration: BoxDecoration(
                                  color: _statusColor(room.status, context),
                                  shape: BoxShape.circle),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(room.type.name.toUpperCase(),
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis),
                        Text('Floor ${room.floor}',
                            overflow: TextOverflow.ellipsis),
                        Text('${room.capacity} guest(s)',
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Text(
                            '₹${room.pricePerNight.toStringAsFixed(0)} / night',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis),
                        Text(room.status.name,
                            style: TextStyle(
                                color: _statusColor(room.status, context),
                                fontSize: 12)),
                      ],
                    ),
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
