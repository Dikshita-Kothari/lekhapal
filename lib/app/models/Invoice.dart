class Invoice {
  final int? id;
  final String invoiceNo;
  final int clientId;
  final int? transportId;
  final String date;
  final String? dueDate;
  final double gst;
  final double total;
  final String status;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  Invoice({
    this.id,
    required this.invoiceNo,
    required this.clientId,
    this.transportId,
    required this.date,
    this.dueDate,
    required this.gst,
    required this.total,
    this.status = 'draft',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from database map
  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id'],
      invoiceNo: map['invoice_no'],
      clientId: map['client_id'],
      transportId: map['transport_id'],
      date: map['date'],
      dueDate: map['due_date'],
      gst: map['gst']?.toDouble() ?? 0.0,
      total: map['total']?.toDouble() ?? 0.0,
      status: map['status'] ?? 'draft',
      notes: map['notes'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_no': invoiceNo,
      'client_id': clientId,
      'transport_id': transportId,
      'date': date,
      'due_date': dueDate,
      'gst': gst,
      'total': total,
      'status': status,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Convert to insert map (without id)
  Map<String, dynamic> toInsertMap() {
    final map = toMap();
    map.remove('id');
    return map;
  }

  // Convert to update map (without id, created_at)
  Map<String, dynamic> toUpdateMap() {
    final map = toMap();
    map.remove('id');
    map.remove('created_at');
    map['updated_at'] = DateTime.now().toIso8601String();
    return map;
  }

  // Copy with method for updates
  Invoice copyWith({
    int? id,
    String? invoiceNo,
    int? clientId,
    int? transportId,
    String? date,
    String? dueDate,
    double? gst,
    double? total,
    String? status,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      clientId: clientId ?? this.clientId,
      transportId: transportId ?? this.transportId,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      gst: gst ?? this.gst,
      total: total ?? this.total,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Invoice{id: $id, invoiceNo: $invoiceNo, clientId: $clientId, total: $total, status: $status}';
  }
}
