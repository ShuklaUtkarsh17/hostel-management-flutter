import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/guest.dart';
import '../../services/firestore_service.dart';

class GuestFormScreen extends StatefulWidget {
  final Guest? guest;
  const GuestFormScreen({super.key, this.guest});

  @override
  State<GuestFormScreen> createState() => _GuestFormScreenState();
}

class _GuestFormScreenState extends State<GuestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _idProof;
  late final TextEditingController _address;
  late final TextEditingController _notes;
  bool _saving = false;

  bool get isEditing => widget.guest != null;

  @override
  void initState() {
    super.initState();
    final g = widget.guest;
    _name = TextEditingController(text: g?.name ?? '');
    _phone = TextEditingController(text: g?.phone ?? '');
    _email = TextEditingController(text: g?.email ?? '');
    _idProof = TextEditingController(text: g?.idProofNumber ?? '');
    _address = TextEditingController(text: g?.address ?? '');
    _notes = TextEditingController(text: g?.notes ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final firestore = context.read<FirestoreService>();
    final guest = Guest(
      id: widget.guest?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      idProofNumber: _idProof.text.trim(),
      address: _address.text.trim(),
      createdAt: widget.guest?.createdAt ?? DateTime.now(),
      notes: _notes.text.trim(),
    );
    if (isEditing) {
      await firestore.updateGuest(guest);
    } else {
      await firestore.addGuest(guest);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Guest' : 'Add Guest')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _idProof,
              decoration: const InputDecoration(labelText: 'ID Proof Number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(isEditing ? 'Save Changes' : 'Add Guest'),
            ),
          ],
        ),
      ),
    );
  }
}
