class Category {
  final int? id;
  final String name;
  final String type; // 'gasto' o 'ingreso'
  final int color; // Color en formato int

  Category({
    this.id,
    required this.name,
    required this.type,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'color': color,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      color: map['color'] as int,
    );
  }

  Category copyWith({
    int? id,
    String? name,
    String? type,
    int? color,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      color: color ?? this.color,
    );
  }
}

