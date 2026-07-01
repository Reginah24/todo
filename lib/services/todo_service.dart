import 'package:cloud_firestore/cloud_firestore.dart';

class TodoService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final CollectionReference _todosCollection = _db.collection('todos');

  static Future<void> addTodo(String title) async {
    await _todosCollection.add({
      'task': title,
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot> getTodosStream() {
    return _todosCollection.orderBy('createdAt', descending: true).snapshots();
  }

  static Future<void> toggleTodo(String id, bool currentStatus) async {
    await _todosCollection.doc(id).update({'completed': !currentStatus});
  }

  static Future<void> updateTodo(String id, String newTitle) async {
    await _todosCollection.doc(id).update({'task': newTitle});
  }

  static Future<void> deleteTodo(String id) async {
    await _todosCollection.doc(id).delete();
  }

  static Future<void> deleteCompletedTodos() async {
    final completed = await _todosCollection
        .where('completed', isEqualTo: true)
        .get();
    for (var doc in completed.docs) {
      await doc.reference.delete();
    }
  }
}
