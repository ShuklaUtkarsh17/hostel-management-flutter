enum RoomType { single, double, dormitory, suite }

enum RoomStatus { available, occupied, maintenance }

class Room {
  final String id;
  final String roomNumber;
  final RoomType type;
  final int capacity;
  final double pricePerNight;
  final RoomStatus status;
  final String floor;

  Room({
    required this.id,
    required this.roomNumber,
    required this.type,
    required this.capacity,
    required this.pricePerNight,
    required this.status,
    required this.floor,
  });

  factory Room.fromMap(String id, Map<String, dynamic> map) {
    return Room(
      id: id,
      roomNumber: map['roomNumber'] ?? '',
      type: RoomType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => RoomType.single,
      ),
      capacity: map['capacity'] ?? 1,
      pricePerNight: (map['pricePerNight'] ?? 0).toDouble(),
      status: RoomStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RoomStatus.available,
      ),
      floor: map['floor'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomNumber': roomNumber,
      'type': type.name,
      'capacity': capacity,
      'pricePerNight': pricePerNight,
      'status': status.name,
      'floor': floor,
    };
  }

  @override
  bool operator ==(Object other) => other is Room && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Room copyWith({
    String? roomNumber,
    RoomType? type,
    int? capacity,
    double? pricePerNight,
    RoomStatus? status,
    String? floor,
  }) {
    return Room(
      id: id,
      roomNumber: roomNumber ?? this.roomNumber,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      status: status ?? this.status,
      floor: floor ?? this.floor,
    );
  }
}
