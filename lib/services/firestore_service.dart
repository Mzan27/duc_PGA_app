import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _db.collection('items');

  Stream<List<Item>> streamItems(String ownerId) {
    return _itemsRef
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs.map(Item.fromFirestore).toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  Future<void> createItem({
    required String name,
    required String ownerId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 200) {
      throw ArgumentError('Item name must be between 1 and 200 characters.');
    }

    await _itemsRef.add({
      'name': trimmed,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateItemName({
    required String id,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed.length > 200) {
      throw ArgumentError('Item name must be between 1 and 200 characters.');
    }

    await _itemsRef.doc(id).update({
      'name': trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteItem(String id) async {
    await _itemsRef.doc(id).delete();
  }
}

