import 'package:cloud_firestore/cloud_firestore.dart';

class TaskService {
  TaskService(this.db, this.uid);
  final FirebaseFirestore db;
  final String uid;
  CollectionReference<Map<String, dynamic>> get collection =>
      db.collection('users').doc(uid).collection('tasks');
  Stream<QuerySnapshot<Map<String, dynamic>>> watch() =>
      collection.snapshots(includeMetadataChanges: true);

  Future<void> create(String title) async {
    await collection.add({'title': title, 'ownerId': uid, 'done': false});
  }

  Future<void> update(String id, String title, bool done) =>
      collection.doc(id).update({'title': title, 'done': done});
  Future<void> delete(String id) => collection.doc(id).delete();
}
