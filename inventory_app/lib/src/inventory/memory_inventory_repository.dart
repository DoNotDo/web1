import 'dart:async';

import 'inventory_repository.dart';
import 'models/inventory_item.dart';

class MemoryInventoryRepository implements InventoryRepository {
  final _controller = StreamController<List<InventoryItem>>.broadcast();
  final List<InventoryItem> _items = [];

  MemoryInventoryRepository() {
    _emit();
  }

  @override
  Stream<List<InventoryItem>> watchItems() => _controller.stream;

  @override
  Future<void> addItem({required String name, required int quantity}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = 'local_$now';
    _items.add(
      InventoryItem(
        id: id,
        name: name.trim(),
        quantity: quantity,
        updatedAtMillis: now,
      ),
    );
    _emit();
  }

  @override
  Future<void> setQuantity({required String id, required int quantity}) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    _items[idx] = _items[idx].copyWith(quantity: quantity, updatedAtMillis: now);
    _emit();
  }

  @override
  Future<void> deleteItem(String id) async {
    _items.removeWhere((e) => e.id == id);
    _emit();
  }

  void _emit() {
    _items.sort((a, b) => b.updatedAtMillis.compareTo(a.updatedAtMillis));
    _controller.add(List.unmodifiable(_items));
  }
}

