class Transaction {
  final int? id;
  final double amount;
  final int categoryId;
  final DateTime date;
  final String? description;
  final String type; // 'gasto' o 'ingreso'

  Transaction({
    this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.description,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'description': description,
      'type': type,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      categoryId: map['categoryId'] as int,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String?,
      type: map['type'] as String,
    );
  }

  Transaction copyWith({
    int? id,
    double? amount,
    int? categoryId,
    DateTime? date,
    String? description,
    String? type,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      description: description ?? this.description,
      type: type ?? this.type,
    );
  }
}

