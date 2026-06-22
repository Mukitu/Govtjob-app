import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getExamCategories() {
    return _db.collection('examCategories').snapshots();
  }

  Stream<QuerySnapshot> getSubjects(String categoryId) {
    return _db
        .collection('subjects')
        .where('examCategoryId', isEqualTo: categoryId)
        .snapshots();
  }

  Stream<QuerySnapshot> getAttemptHistory(String userId) {
    return _db
        .collection('attempts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<List<Map<String, dynamic>>> fetchAttemptHistoryOnce(String userId, {int limit = 30}) async {
    final snap = await _db
        .collection('attempts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  Future<void> saveAttempt({
    required String userId,
    required String examType,
    required String category,
    required String subject,
    required int score,
    required int total,
  }) async {
    await _db.collection('attempts').add({
      'userId': userId,
      'examType': examType,
      'category': category,
      'subject': subject,
      'score': score,
      'total': total,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String?> getCheatSheet(String subjectId) async {
    final doc = await _db.collection('cheatSheets').doc(subjectId).get();
    if (doc.exists) {
      return doc.data()?['content'] as String?;
    }
    return null;
  }

  Future<void> saveCheatSheet(String subjectId, String subjectName, String content) async {
    await _db.collection('cheatSheets').doc(subjectId).set({
      'subjectName': subjectName,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> fetchAllSubjects() async {
    final snap = await _db.collection('subjects').get();
    return snap.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }
}