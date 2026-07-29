import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';

class RoomFormScreen extends StatefulWidget {
  final Room? room;
  const RoomFormScreen({super.key, this.room});

  @override
  State<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<RoomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _roomNumber;
  late final TextEditingController _floor;
  late final TextEditingController _capacity;
  late final TextEditingController _price;
  late RoomType _type;
  late RoomStatus _status;
  bool _saving = false;

  bool get isEditing => widget.room != null;

  @override
  void initState() {
    super.initState();
    final r = widget.room;
    _roomNumber = TextEditingController(text: r?.roomNumber ?? '');
    _floor = TextEditingController(text: r?.floor ?? '');
    _capacity = TextEditingController(text: r?.capacity.toString() ?? '1');
    _price = TextEditingController(text: r?.pricePerNight.toString() ?? '');
    _type = r?.type ?? RoomType.single;
    _status = r?.status ?? RoomStatus.available;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final firestore = context.read<FirestoreService>();
    final room = Room(
      id: widget.room?.id ?? const Uuid().v4(),
      roomNumber: _roomNumber.text.trim(),
      type: _type,
      capacity: int.tryParse(_capacity.text) ?? 1,
      pricePerNight: double.tryParse(_price.text) ?? 0,
      status: _status,
      floor: _floor.text.trim(),
    );
    if (isEditing) {
      await firestore.updateRoom(room);
    } else {
      await firestore.addRoom(room);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete room?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await context.read<FirestoreService>().deleteRoom(widget.room!.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Room' : 'Add Room'),
        actions: [
          if (isEditing) IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _roomNumber,
              decoration: const InputDecoration(labelText: 'Room Number', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _floor,
              decoration: const InputDecoration(labelText: 'Floor', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RoomType>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Room Type', border: OutlineInputBorder()),
              items: RoomType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _capacity,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Capacity', border: OutlineInputBorder()),
              validator: (v) => (int.tryParse(v ?? '') == null) ? 'Enter a number' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Price per Night (₹)', border: OutlineInputBorder()),
              validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter a valid amount' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RoomStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
              items: RoomStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(isEditing ? 'Save Changes' : 'Add Room'),
            ),
          ],
        ),
      ),
    );
  }
}
