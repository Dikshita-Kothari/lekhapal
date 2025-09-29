class InvoiceTemplate {
  final int? id;
  final String name;
  final String description;
  final String templateType; // 'classic', 'modern', 'minimal', 'corporate'
  final Map<String, dynamic> config; // Template-specific configuration
  final bool isDefault;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  InvoiceTemplate({
    this.id,
    required this.name,
    required this.description,
    required this.templateType,
    required this.config,
    this.isDefault = false,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert from database Map to InvoiceTemplate object
  factory InvoiceTemplate.fromMap(Map<String, dynamic> map) {
    return InvoiceTemplate(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      templateType: map['template_type'] as String,
      config: Map<String, dynamic>.from(map['config'] as Map),
      isDefault: (map['is_default'] as int) == 1,
      isActive: (map['is_active'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  // Convert InvoiceTemplate object to database Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'template_type': templateType,
      'config': config,
      'is_default': isDefault ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Convert to Map for insert (without id and with current timestamp)
  Map<String, dynamic> toInsertMap() {
    final now = DateTime.now().toIso8601String();
    return {
      'name': name,
      'description': description,
      'template_type': templateType,
      'config': config,
      'is_default': isDefault ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': now,
      'updated_at': now,
    };
  }

  // Convert to Map for update (without id but with updated timestamp)
  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'description': description,
      'template_type': templateType,
      'config': config,
      'is_default': isDefault ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  // Create a copy with updated fields
  InvoiceTemplate copyWith({
    int? id,
    String? name,
    String? description,
    String? templateType,
    Map<String, dynamic>? config,
    bool? isDefault,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InvoiceTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      templateType: templateType ?? this.templateType,
      config: config ?? this.config,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'InvoiceTemplate{id: $id, name: $name, templateType: $templateType, isDefault: $isDefault}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceTemplate &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          templateType == other.templateType;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ templateType.hashCode;
}
