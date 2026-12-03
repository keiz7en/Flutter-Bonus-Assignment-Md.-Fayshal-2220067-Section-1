import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FirestoreStudentsPage extends StatelessWidget {
  const FirestoreStudentsPage({super.key});

  void _openForm(BuildContext context, {StudentModel? student}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddStudentsPage(student: student)),
    );
  }

  Future<void> _delete(BuildContext context, StudentModel student) async {
    final provider = context.read<StudentManagementProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete student?'),
            content: Text('Remove ${student.name} from Firestore?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirmed != true || !context.mounted) return;
    String message;
    try {
      await provider.deleteStudent(documentId: student.documentId!);
      message = 'Student deleted.';
    } catch (error) {
      message = 'Could not delete the student from Firestore.';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentManagementProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student List · Live Firestore'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Student',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<StudentModel>>(
        stream: provider.students,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load students. Check Firestore access.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final students = snapshot.data!;
          if (students.isEmpty) {
            return const Center(
              child: Text('No students yet. Tap + to add one.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 88),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return StudentCard(
                key: ValueKey(student.documentId),
                student: student,
                onEdit: () => _openForm(context, student: student),
                onDelete: () => _delete(context, student),
              );
            },
          );
        },
      ),
    );
  }
}
