import 'models/inventory_item.dart';

abstract class InventoryRepository {
  Stream<List<InventoryItem>> watchItems();

  Future<void> addItem({
    required String name,
    required int quantity,
  });

  Future<void> setQuantity({
    required String id,
    required int quantity,
  });

  Future<void> deleteItem(String id);
}

