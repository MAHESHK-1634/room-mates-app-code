class CollectionModel {
  final String id;
  final String roommateId;
  final String roommateName;
  final double amount;
  final DateTime date;
  final String? note;
  final String collectedBy;
  final DateTime createdAt;

  const CollectionModel({
    required this.id,
    required this.roommateId,
    required this.roommateName,
    required this.amount,
    required this.date,
    this.note,
    required this.collectedBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roommateId': roommateId,
      'roommateName': roommateName,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'collectedBy': collectedBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'] ?? '',
      roommateId: map['roommateId'] ?? '',
      roommateName: map['roommateName'] ?? '',
      amount: (map['amount'] is num) ? (map['amount'] as num).toDouble() : 0.0,
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      note: map['note'],
      collectedBy: map['collectedBy'] ?? 'Admin',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  CollectionModel copyWith({
    String? id,
    String? roommateId,
    String? roommateName,
    double? amount,
    DateTime? date,
    String? note,
    String? collectedBy,
    DateTime? createdAt,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      roommateId: roommateId ?? this.roommateId,
      roommateName: roommateName ?? this.roommateName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      collectedBy: collectedBy ?? this.collectedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
