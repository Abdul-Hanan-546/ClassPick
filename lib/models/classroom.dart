/// A class (for example "Class 9-A") that owns a list of students.
class Classroom {
  const Classroom({
    required this.id,
    required this.name,
    this.studentCount = 0,
  });

  final int id;
  final String name;

  /// Number of students registered in this class. Filled by queries that
  /// join the students table; it is not stored in the classes table.
  final int studentCount;

  factory Classroom.fromMap(Map<String, Object?> map) {
    return Classroom(
      id: map['id'] as int,
      name: map['class_name'] as String,
      studentCount: (map['student_count'] as int?) ?? 0,
    );
  }

  Map<String, Object?> toMap() => {'id': id, 'class_name': name};

  Classroom copyWith({String? name, int? studentCount}) {
    return Classroom(
      id: id,
      name: name ?? this.name,
      studentCount: studentCount ?? this.studentCount,
    );
  }
}
