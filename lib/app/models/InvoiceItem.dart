class InvoiceItem {
  final int? id;
  final int invoiceId;
  final int? productId; // Made optional to allow custom items
  final String itemName; // For custom items
  final double quantity;
  final double rate;
  final double amount;
  final String createdAt;
  final String updatedAt;

  InvoiceItem({
    this.id,
    required this.invoiceId,
    this.productId,
    required this.itemName,
    required this.quantity,
    required this.rate,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from database map
  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      invoiceId: map['invoice_id'],
      productId: map['product_id'],
      itemName: map['item_name'] ?? '',
      quantity: map['quantity']?.toDouble() ?? 0.0,
      rate: map['rate']?.toDouble() ?? 0.0,
      amount: map['amount']?.toDouble() ?? 0.0,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'item_name': itemName,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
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
  InvoiceItem copyWith({
    int? id,
    int? invoiceId,
    int? productId,
    String? itemName,
    double? quantity,
    double? rate,
    double? amount,
    String? createdAt,
    String? updatedAt,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      productId: productId ?? this.productId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'InvoiceItem{id: $id, itemName: $itemName, quantity: $quantity, rate: $rate, amount: $amount}';
  }
}
