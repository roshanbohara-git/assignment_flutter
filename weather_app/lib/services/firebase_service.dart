// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// For date formatting (add intl package in pubspec.yaml)

class FirestoreService {
  static Future<void> addOrUpdateSearchHistory(String city) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final historyRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('history');

    final querySnapshot = await historyRef
        .where('name', isEqualTo: city)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      // Update timestamp of existing document
      await querySnapshot.docs.first.reference.update({
        'timestamp': FieldValue.serverTimestamp(),
      });
    } else {
      // Add new document
      await historyRef.add({
        'name': city,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  static Stream<QuerySnapshot> getSearchHistory() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  static Future<void> removeHistoryEntry(String docId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .doc(docId)
        .delete();
  }

  static Future<void> clearAllHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final historyRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('history');

    final snapshot = await historyRef.get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
