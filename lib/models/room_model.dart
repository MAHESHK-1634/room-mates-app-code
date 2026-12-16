class RoomModel {
  final String id;
  final String name;
  final String code;
  final String address;
  final DateTime createdAt;
  final List<String> memberIds;

  const RoomModel({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    required this.createdAt,
    required this.memberIds,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'memberIds': memberIds,
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map) {
    return RoomModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      address: map['address'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      memberIds: List<String>.from(map['memberIds'] ?? []),
    );
  }
}
