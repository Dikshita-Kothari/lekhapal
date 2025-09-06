class Product {
  final int? id;
  final String name;
  final double rate;
  final String? description;
  final String? hsnCode;
  final String? unit;
  final double? taxPercent;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    this.id,
    required this.name,
    required this.rate,
    this.description,
    this.hsnCode,
    this.unit,
    this.taxPercent,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert from database Map to Product object
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      rate: (map['rate'] as num).toDouble(),
      description: map['description'] as String?,
      hsnCode: map['hsn_code'] as String?,
      unit: map['unit'] as String?,
      taxPercent: map['tax_percent'] != null ? (map['tax_percent'] as num).toDouble() : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  // Convert Product object to database Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rate': rate,
      'description': description,
      'hsn_code': hsnCode,
      'unit': unit,
      'tax_percent': taxPercent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Convert to Map for insert (without id and with current timestamp)
  Map<String, dynamic> toInsertMap() {
    final now = DateTime.now().toIso8601String();
    return {
      'name': name,
      'rate': rate,
      'description': description,
      'hsn_code': hsnCode,
      'unit': unit,
      'tax_percent': taxPercent,
      'created_at': now,
      'updated_at': now,
    };
  }

  // Convert to Map for update (without id but with updated timestamp)
  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'rate': rate,
      'description': description,
      'hsn_code': hsnCode,
      'unit': unit,
      'tax_percent': taxPercent,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  // Create a copy with updated fields
  Product copyWith({
    int? id,
    String? name,
    double? rate,
    String? description,
    String? hsnCode,
    String? unit,
    double? taxPercent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      rate: rate ?? this.rate,
      description: description ?? this.description,
      hsnCode: hsnCode ?? this.hsnCode,
      unit: unit ?? this.unit,
      taxPercent: taxPercent ?? this.taxPercent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'Product{id: $id, name: $name, rate: $rate, description: $description, hsnCode: $hsnCode, unit: $unit, taxPercent: $taxPercent}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          rate == other.rate &&
          description == other.description &&
          hsnCode == other.hsnCode &&
          unit == other.unit &&
          taxPercent == other.taxPercent;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      rate.hashCode ^
      description.hashCode ^
      hsnCode.hashCode ^
      unit.hashCode ^
      taxPercent.hashCode;
}
