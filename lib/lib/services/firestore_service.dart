import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get workers =>
      db.collection('workers');

  CollectionReference<Map<String, dynamic>> get categories =>
      db.collection('categories');

  CollectionReference<Map<String, dynamic>> get bookings =>
      db.collection('bookings');

  Stream<QuerySnapshot<Map<String, dynamic>>> approvedWorkers() {
    return workers
        .where('status', isEqualTo: 'approved')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> allWorkers() {
    return workers.orderBy('createdAt', descending: true).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> allCategories() {
    return categories.orderBy('name').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> activeCategories() {
    return categories
        .where('active', isEqualTo: true)
        .orderBy('name')
        .snapshots();
  }

  Future<void> registerWorker(Map<String, dynamic> data) async {
    await workers.add({
      ...data,
      'status': 'pending',
      'verified': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setWorkerStatus(String id, String status) async {
    await workers.doc(id).update({
      'status': status,
      'verified': status == 'approved',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteWorker(String id) {
    return workers.doc(id).delete();
  }

  Future<void> addCategory(String name) async {
    await categories.add({
      'name': name.trim(),
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCategory(
    String id,
    String name,
    bool active,
  ) async {
    await categories.doc(id).update({
      'name': name.trim(),
      'active': active,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCategory(String id) {
    return categories.doc(id).delete();
  }

  Future<void> createBooking(Map<String, dynamic> data) async {
    await bookings.add({
      ...data,
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> isAdmin(String uid) async {
    final doc = await db.collection('admins').doc(uid).get();

    return doc.exists && doc.data()?['active'] == true;
  }
}
