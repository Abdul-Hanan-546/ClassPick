/// A student that belongs to exactly one class.
class Student {
  const Student({
    required this.id,
    required this.classId,
    required this.name,
    required this.rollNumber,
  });

  final int id;
  final int classId;
  final String name;

  /// Stored as text so values such as "001" keep their leading zeros.
  final String rollNumber;

  factory Student.fromMap(Map<String, Object?> map) {
    return Student(
      id: map['id'] as int,
      classId: map['class_id'] as int,
      name: map['student_name'] as String,
      rollNumber: map['roll_number'] as String,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'class_id': classId,
        'student_name': name,
        'roll_number': rollNumber,
      };

  Student copyWith({String? name, String? rollNumber}) {
    return Student(
      id: id,
      classId: classId,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
    );
  }
}
