import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseHelpers {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<int> getNextId(String collection) async {
    final counterRef = _db.collection('counters').doc(collection);
    final result = await _db.runTransaction((transaction) async {
      final docSnapshot = await transaction.get(counterRef);
      if (!docSnapshot.exists) {
        transaction.set(counterRef, {'id': 1});
        return 1;
      }
      final nextId = (docSnapshot.data()?['id'] as int? ?? 0) + 1;
      transaction.update(counterRef, {'id': nextId});
      return nextId;
    });
    return result;
  }
}
