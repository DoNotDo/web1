class InventoryItem {
  InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.updatedAtMillis,
  });

  final String id;
  final String name;
  final int quantity;
  final int updatedAtMillis;

  InventoryItem copyWith({
    String? id,
    String? name,
    int? quantity,
    int? updatedAtMillis,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      updatedAtMillis: updatedAtMillis ?? this.updatedAtMillis,
    );
  }
}

