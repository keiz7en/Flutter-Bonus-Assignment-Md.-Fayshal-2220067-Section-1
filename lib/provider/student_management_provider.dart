import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentManagementProvider {
  StudentManagementProvider(FirebaseFirestore firestore, {required String uid})
    : _students = firestore
          .collection('users')
          .doc(uid)
          .collection('students') {
    _studentSnapshots = _students
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => StudentModel.fromJson(doc.data(), documentId: doc.id),
              )
              .toList(growable: false),
        );
  }

  final CollectionReference<Map<String, dynamic>> _students;
  late final Stream<List<StudentModel>> _studentSnapshots;
  Stream<List<StudentModel>> get students => _studentSnapshots;

  Future<void> addStudent({required StudentModel student}) async {
    await _students.add({
      ...student.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStudent({required StudentModel student}) {
    final documentId = student.documentId;
    if (documentId == null) {
      throw ArgumentError('A Firestore document ID is required to update.');
    }
    return _students.doc(documentId).update(student.toJson());
  }

  Future<void> deleteStudent({required String documentId}) {
    return _students.doc(documentId).delete();
  }
}
