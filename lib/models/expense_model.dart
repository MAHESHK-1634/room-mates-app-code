class ExpenseModel {
  final String id;
  final String expenseName;
  final double amount;
  final String category;
  final String paidBy;
  final String paidByUserId;
  final DateTime date;
  final String time;
  final String? note;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final String? updatedBy;

  const ExpenseModel({
    required this.id,
    required this.expenseName,
    required this.amount,
    required this.category,
    required this.paidBy,
    required this.paidByUserId,
    required this.date,
    required this.time,
    this.note,
    required this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expenseName': expenseName,
      'amount': amount,
      'category': category,
      'paidBy': paidBy,
      'paidByUserId': paidByUserId,
      'date': date.toIso8601String(),
      'time': time,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] ?? '',
      expenseName: map['expenseName'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] ?? 'Other',
      paidBy: map['paidBy'] ?? '',
      paidByUserId: map['paidByUserId'] ?? '',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      time: map['time'] ?? '12:00 PM',
      note: map['note'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt:
          map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
      createdBy: map['createdBy'],
      updatedBy: map['updatedBy'],
    );
  }

  ExpenseModel copyWith({
    String? id,
    String? expenseName,
    double? amount,
    String? category,
    String? paidBy,
    String? paidByUserId,
    DateTime? date,
    String? time,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      expenseName: expenseName ?? this.expenseName,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      paidBy: paidBy ?? this.paidBy,
      paidByUserId: paidByUserId ?? this.paidByUserId,
      date: date ?? this.date,
      time: time ?? this.time,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
}
