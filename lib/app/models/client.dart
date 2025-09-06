class Client {
  final int? id;
  final String name;
  final String? mobileNo;
  final String? email;
  final String? address;
  final String? gstNo;
  final String? state;
  final DateTime createdAt;
  final DateTime updatedAt;

  Client({
    this.id,
    required this.name,
    this.mobileNo,
    this.email,
    this.address,
    this.gstNo,
    this.state,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert from database Map to Client object
  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'] as int?,
      name: map['name'] as String,
      mobileNo: map['mobile_no'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      gstNo: map['gst_no'] as String?,
      state: map['state'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  // Convert Client object to database Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile_no': mobileNo,
      'email': email,
      'address': address,
      'gst_no': gstNo,
      'state': state,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Convert to Map for insert (without id and with current timestamp)
  Map<String, dynamic> toInsertMap() {
    final now = DateTime.now().toIso8601String();
    return {
      'name': name,
      'mobile_no': mobileNo,
      'email': email,
      'address': address,
      'gst_no': gstNo,
      'state': state,
      'created_at': now,
      'updated_at': now,
    };
  }

  // Convert to Map for update (without id but with updated timestamp)
  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'mobile_no': mobileNo,
      'email': email,
      'address': address,
      'gst_no': gstNo,
      'state': state,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  // Create a copy with updated fields
  Client copyWith({
    int? id,
    String? name,
    String? mobileNo,
    String? email,
    String? address,
    String? gstNo,
    String? state,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      mobileNo: mobileNo ?? this.mobileNo,
      email: email ?? this.email,
      address: address ?? this.address,
      gstNo: gstNo ?? this.gstNo,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'Client{id: $id, name: $name, mobileNo: $mobileNo, email: $email, address: $address, gstNo: $gstNo, state: $state}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Client &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          mobileNo == other.mobileNo &&
          email == other.email &&
          address == other.address &&
          gstNo == other.gstNo &&
          state == other.state;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      mobileNo.hashCode ^
      email.hashCode ^
      address.hashCode ^
      gstNo.hashCode ^
      state.hashCode;
}
