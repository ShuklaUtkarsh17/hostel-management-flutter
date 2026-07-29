import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/guest.dart';
import '../../services/firestore_service.dart';
import '../../services/contact_service.dart';
import 'guest_form_screen.dart';

class GuestsScreen extends StatelessWidget {
  const GuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final contact = context.read<ContactService>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const GuestFormScreen()),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Guest'),
      ),
      body: StreamBuilder<List<Guest>>(
        stream: firestore.streamGuests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final guests = snapshot.data ?? [];
          if (guests.isEmpty) {
            return const _EmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 90, top: 8),
            itemCount: guests.length,
            itemBuilder: (context, i) {
              final guest = guests[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(child: Text(guest.name.isNotEmpty ? guest.name[0].toUpperCase() : '?')),
                  title: Text(guest.name),
                  subtitle: Text('${guest.phone}\n${guest.email}'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      switch (value) {
                        case 'sms':
                          await contact.sendSms(guest.phone, 'Hello ${guest.name}, this is a message from your hostel.');
                          break;
                        case 'email':
                          await contact.sendEmail(guest.email, 'Message from Hostel', 'Hello ${guest.name},\n\n');
                          break;
                        case 'edit':
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => GuestFormScreen(guest: guest)));
                          break;
                        case 'delete':
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete guest?'),
                              content: Text('This will permanently remove ${guest.name}.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirm == true) await firestore.deleteGuest(guest.id);
                          break;
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'sms', child: ListTile(leading: Icon(Icons.sms_outlined), title: Text('Send SMS'))),
                      PopupMenuItem(value: 'email', child: ListTile(leading: Icon(Icons.email_outlined), title: Text('Send Email'))),
                      PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit'))),
                      PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete'))),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => GuestFormScreen(guest: guest))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, size: 72, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          const Text('No guests yet'),
          const Text('Tap "Add Guest" to register your first guest.'),
        ],
      ),
    );
  }
}
