class Transport {
  final int? id;
  final String name;
  final String? no;
  final DateTime createdAt;
  final DateTime updatedAt;

  Transport({
    this.id,
    required this.name,
    this.no,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert from database Map to Transport object
  factory Transport.fromMap(Map<String, dynamic> map) {
    return Transport(
      id: map['id'] as int?,
      name: map['name'] as String,
      no: map['no'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  // Convert Transport object to database Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'no': no,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Convert to Map for insert (without id and with current timestamp)
  Map<String, dynamic> toInsertMap() {
    final now = DateTime.now().toIso8601String();
    return {
      'name': name,
      'no': no,
      'created_at': now,
      'updated_at': now,
    };
  }

  // Convert to Map for update (without id but with updated timestamp)
  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'no': no,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  // Create a copy with updated fields
  Transport copyWith({
    int? id,
    String? name,
    String? no,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transport(
      id: id ?? this.id,
      name: name ?? this.name,
      no: no ?? this.no,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'Transport{id: $id, name: $name, no: $no}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transport &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          no == other.no;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ no.hashCode;
}
