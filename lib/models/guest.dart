import 'package:cloud_firestore/cloud_firestore.dart';

class Guest {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String idProofNumber; // Aadhar / Passport / Driving License
  final String address;
  final DateTime createdAt;
  final String notes;

  Guest({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.idProofNumber,
    required this.address,
    required this.createdAt,
    this.notes = '',
  });

  factory Guest.fromMap(String id, Map<String, dynamic> map) {
    return Guest(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      idProofNumber: map['idProofNumber'] ?? '',
      address: map['address'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'idProofNumber': idProofNumber,
      'address': address,
      'createdAt': Timestamp.fromDate(createdAt),
      'notes': notes,
    };
  }

  @override
  bool operator ==(Object other) => other is Guest && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Guest copyWith({
    String? name,
    String? phone,
    String? email,
    String? idProofNumber,
    String? address,
    String? notes,
  }) {
    return Guest(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      idProofNumber: idProofNumber ?? this.idProofNumber,
      address: address ?? this.address,
      createdAt: createdAt,
      notes: notes ?? this.notes,
    );
  }
}
