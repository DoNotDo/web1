import 'package:cloud_firestore/cloud_firestore.dart';

import 'inventory_repository.dart';
import 'models/inventory_item.dart';

class FirestoreInventoryRepository implements InventoryRepository {
  FirestoreInventoryRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('inventory_items');

  @override
  Stream<List<InventoryItem>> watchItems() {
    return _col.orderBy('updatedAt', descending: true).snapshots().map((snap) {
      return snap.docs.map((d) {
        final data = d.data();
        final name = (data['name'] as String?) ?? '';
        final quantity = (data['quantity'] as num?)?.toInt() ?? 0;

        final updatedAt = data['updatedAt'];
        final updatedAtMillis = updatedAt is Timestamp
            ? updatedAt.millisecondsSinceEpoch
            : (updatedAt as num?)?.toInt() ?? 0;

        return InventoryItem(
          id: d.id,
          name: name,
          quantity: quantity,
          updatedAtMillis: updatedAtMillis,
        );
      }).toList(growable: false);
    });
  }

  @override
  Future<void> addItem({required String name, required int quantity}) async {
    await _col.add({
      'name': name.trim(),
      'quantity': quantity,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> setQuantity({required String id, required int quantity}) async {
    await _col.doc(id).set(
      {
        'quantity': quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteItem(String id) async {
    await _col.doc(id).delete();
  }
}

