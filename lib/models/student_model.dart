class StudentModel {
  final String? documentId;
  final int id;
  final String name;
  final String department;
  final double cgpa;

  const StudentModel({
    this.documentId,
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  factory StudentModel.fromJson(
    Map<String, dynamic> json, {
    required String documentId,
  }) {
    return StudentModel(
      documentId: documentId,
      id: json['id'] as int,
      name: json['name'] as String,
      department: json['department'] as String,
      cgpa: (json['cgpa'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'department': department,
    'cgpa': cgpa,
  };

  @override
  String toString() {
    return "ID: $id , name: $name, dis: $department , CGPA: $cgpa ";
  }
}
