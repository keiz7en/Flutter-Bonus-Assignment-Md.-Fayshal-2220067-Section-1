import 'dart:async';

import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/firestore_students_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _TestStudentProvider implements StudentManagementProvider {
  final _controller = StreamController<List<StudentModel>>();
  final _records = <String, StudentModel>{};

  @override
  Stream<List<StudentModel>> get students => _controller.stream;

  void emitSnapshot() => _controller.add(_records.values.toList());

  @override
  Future<void> addStudent({required StudentModel student}) async {
    _records['test-doc'] = StudentModel.fromJson(
      student.toJson(),
      documentId: 'test-doc',
    );
    emitSnapshot();
  }

  @override
  Future<void> updateStudent({required StudentModel student}) async {
    _records[student.documentId!] = student;
    emitSnapshot();
  }

  @override
  Future<void> deleteStudent({required String documentId}) async {
    _records.remove(documentId);
    emitSnapshot();
  }
}

void main() {
  test(
    'StudentModel keeps its document ID separate and reads numeric CGPA',
    () {
      final student = StudentModel.fromJson({
        'id': 2345678,
        'name': 'Sample Student',
        'department': 'CSE',
        'cgpa': 4,
      }, documentId: 'doc-1');
      expect(student.documentId, 'doc-1');
      expect(student.cgpa, 4.0);
      expect(student.toJson(), {
        'id': 2345678,
        'name': 'Sample Student',
        'department': 'CSE',
        'cgpa': 4.0,
      });
    },
  );

  testWidgets('live list shows create, edit and confirmed delete', (
    tester,
  ) async {
    final provider = _TestStudentProvider();
    addTearDown(provider._controller.close);
    await tester.pumpWidget(
      Provider<StudentManagementProvider>.value(
        value: provider,
        child: const MaterialApp(home: FirestoreStudentsPage()),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    provider.emitSnapshot();
    await tester.pumpAndSettle();
    expect(find.text('No students yet. Tap + to add one.'), findsOneWidget);

    await tester.tap(find.byTooltip('Add Student'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Student'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a seven-digit student ID'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sample Student');
    await tester.enterText(fields.at(1), '2345678');
    await tester.enterText(fields.at(2), '3.75');
    await tester.enterText(fields.at(3), 'CSE');
    await tester.tap(find.text('Save Student'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Student'), findsOneWidget);
    expect(find.textContaining('3.75'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit student'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), '3.90');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3.90'), findsOneWidget);
    expect(find.textContaining('3.75'), findsNothing);

    await tester.tap(find.byTooltip('Delete student'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Student'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete student'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Student'), findsNothing);
    expect(find.text('No students yet. Tap + to add one.'), findsOneWidget);
  });
}
