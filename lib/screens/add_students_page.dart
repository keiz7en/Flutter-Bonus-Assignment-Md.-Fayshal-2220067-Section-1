import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddStudentsPage extends StatefulWidget {
  const AddStudentsPage({super.key, this.student});

  final StudentModel? student;

  @override
  State<AddStudentsPage> createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _id;
  late final TextEditingController _cgpa;
  late final TextEditingController _department;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final student = widget.student;
    _name = TextEditingController(text: student?.name);
    _id = TextEditingController(text: student?.id.toString());
    _cgpa = TextEditingController(text: student?.cgpa.toString());
    _department = TextEditingController(text: student?.department);
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _cgpa.dispose();
    _department.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final provider = context.read<StudentManagementProvider>();
    final student = StudentModel(
      documentId: widget.student?.documentId,
      id: int.parse(_id.text.trim()),
      name: _name.text.trim(),
      department: _department.text.trim(),
      cgpa: double.parse(_cgpa.text.trim()),
    );
    final editing = widget.student != null;
    setState(() => _saving = true);
    try {
      if (editing) {
        await provider.updateStudent(student: student);
      } else {
        await provider.addStudent(student: student);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editing ? 'Student updated.' : 'Student saved.'),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the student to Firestore.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: Colors.pink),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.student == null ? 'Add Student' : 'Edit Student'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 120,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              decoration: _decoration('Student Name', Icons.person),
              validator:
                  (value) =>
                      (value ?? '').trim().length < 5
                          ? 'Name must be at least 5 characters'
                          : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _id,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              decoration: _decoration('Student ID', Icons.badge),
              validator:
                  (value) =>
                      RegExp(r'^[1-9][0-9]{6}$').hasMatch((value ?? '').trim())
                          ? null
                          : 'Enter a seven-digit student ID',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cgpa,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _decoration('Student CGPA', Icons.numbers),
              validator: (value) {
                final cgpa = double.tryParse((value ?? '').trim());
                return cgpa == null || !cgpa.isFinite || cgpa < 0 || cgpa > 4
                    ? 'Enter a CGPA between 0 and 4'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _department,
              maxLength: 120,
              enabled: !_saving,
              textInputAction: TextInputAction.done,
              decoration: _decoration('Department', Icons.school),
              validator:
                  (value) =>
                      (value ?? '').trim().isEmpty
                          ? 'Department is required'
                          : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving
                    ? 'Saving…'
                    : widget.student == null
                    ? 'Save Student'
                    : 'Save Changes',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
