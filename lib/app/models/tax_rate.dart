class TaxRate {
  final int? id;
  final String name;
  final String? description;
  final double rate;
  final String type; // 'percentage' or 'fixed'
  final String status; // 'active' or 'inactive'
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TaxRate({
    this.id,
    required this.name,
    this.description,
    required this.rate,
    this.type = 'percentage',
    this.status = 'active',
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  // Convert from database map
  factory TaxRate.fromMap(Map<String, dynamic> map) {
    return TaxRate(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      rate: map['rate']?.toDouble() ?? 0.0,
      type: map['type'] ?? 'percentage',
      status: map['status'] ?? 'active',
      notes: map['notes'],
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }

  // Convert to database map
  Map<String, dynamic> toMap() {
    final now = DateTime.now().toIso8601String();
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'rate': rate,
      'type': type,
      'status': status,
      'notes': notes,
      'created_at': createdAt?.toIso8601String() ?? now,
      'updated_at': now,
    };
  }

  // Copy with method for updates
  TaxRate copyWith({
    int? id,
    String? name,
    String? description,
    double? rate,
    String? type,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaxRate(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      rate: rate ?? this.rate,
      type: type ?? this.type,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'TaxRate{id: $id, name: $name, rate: $rate, type: $type, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaxRate && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
