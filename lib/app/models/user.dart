class User {
  final int? id;
  final String name;
  final String email;
  final String? phone;
  final String? company;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? zipCode;
  final String? gstNo;
  final String? panNo;
  final String? website;
  final String? logo;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  User({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    this.company,
    this.address,
    this.city,
    this.state,
    this.country,
    this.zipCode,
    this.gstNo,
    this.panNo,
    this.website,
    this.logo,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      company: map['company'],
      address: map['address'],
      city: map['city'],
      state: map['state'],
      country: map['country'],
      zipCode: map['zip_code'],
      gstNo: map['gst_no'],
      panNo: map['pan_no'],
      website: map['website'],
      logo: map['logo'],
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] ?? '',
      updatedAt: map['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'zip_code': zipCode,
      'gst_no': gstNo,
      'pan_no': panNo,
      'website': website,
      'logo': logo,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Map<String, dynamic> toInsertMap() {
    final map = toMap();
    map.remove('id');
    return map;
  }

  Map<String, dynamic> toUpdateMap() {
    final map = toMap();
    map.remove('id');
    map['updated_at'] = DateTime.now().toIso8601String();
    return map;
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? address,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    String? gstNo,
    String? panNo,
    String? website,
    String? logo,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zipCode: zipCode ?? this.zipCode,
      gstNo: gstNo ?? this.gstNo,
      panNo: panNo ?? this.panNo,
      website: website ?? this.website,
      logo: logo ?? this.logo,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
