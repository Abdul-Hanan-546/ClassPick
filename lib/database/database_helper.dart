import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/classroom.dart';
import '../models/student.dart';
import '../utils/app_exceptions.dart';
import '../utils/natural_sort.dart';
import '../utils/validators.dart';

/// Single access point for the local SQLite database (offline storage).
///
/// IMPORTANT: never use `ConflictAlgorithm.replace` on the classes table.
/// SQLite implements REPLACE as "delete the old row, insert a new one", which
/// would trigger ON DELETE CASCADE and wipe the class's students. Renaming a
/// class therefore uses a plain UPDATE.
class DatabaseHelper {
  DatabaseHelper._internal([this._pathOverride]);

  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Creates a helper that uses [path] (for example an in-memory database).
  @visibleForTesting
  factory DatabaseHelper.forTesting(String path) =>
      DatabaseHelper._internal(path);

  static const String _dbName = 'classpick.db';
  static const int _dbVersion = 1;

  /// Maximum number of students allowed in one class.
  static const int maxStudentsPerClass = 200;

  final String? _pathOverride;
  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    final opening = _opening ??= _open();
    try {
      final db = await opening;
      _db = db;
      return db;
    } catch (_) {
      _opening = null; // allow a retry after a failed start
      rethrow;
    }
  }

  /// Opens (and if needed creates) the database. Called from the splash screen.
  Future<void> init() async {
    await database;
  }

  @visibleForTesting
  Future<void> close() async {
    final db = _db;
    _db = null;
    _opening = null;
    await db?.close();
  }

  Future<Database> _open() async {
    final path = _pathOverride ?? p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        // SQLite ignores foreign keys unless this is switched on for every
        // connection. Cascading deletes depend on it.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE classes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_name TEXT NOT NULL UNIQUE COLLATE NOCASE
      )
    ''');
    // UNIQUE(class_id, roll_number) also gives SQLite an index on class_id.
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_id INTEGER NOT NULL,
        student_name TEXT NOT NULL,
        roll_number TEXT NOT NULL COLLATE NOCASE,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE,
        UNIQUE (class_id, roll_number)
      )
    ''');
  }

  // ---------------------------------------------------------------------------
  // Totals
  // ---------------------------------------------------------------------------

  Future<int> countClasses() async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM classes'),
        ) ??
        0;
  }

  Future<int> countAllStudents() async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM students'),
        ) ??
        0;
  }

  Future<int> countStudents(int classId) async {
    final db = await database;
    return _countStudentsIn(db, classId);
  }

  Future<int> _countStudentsIn(DatabaseExecutor executor, int classId) async {
    return Sqflite.firstIntValue(
          await executor.rawQuery(
            'SELECT COUNT(*) FROM students WHERE class_id = ?',
            [classId],
          ),
        ) ??
        0;
  }

  // ---------------------------------------------------------------------------
  // Classes
  // ---------------------------------------------------------------------------

  /// All classes with their student counts. A non-empty [query] keeps only
  /// classes whose name contains it (case-insensitive).
  Future<List<Classroom>> getClasses({String query = ''}) async {
    final db = await database;
    final text = query.trim();
    final rows = await db.rawQuery('''
      SELECT c.id AS id,
             c.class_name AS class_name,
             COUNT(s.id) AS student_count
      FROM classes c
      LEFT JOIN students s ON s.class_id = c.id
      ${text.isEmpty ? '' : 'WHERE instr(LOWER(c.class_name), LOWER(?)) > 0'}
      GROUP BY c.id
    ''', text.isEmpty ? null : [text]);

    final classes = rows.map(Classroom.fromMap).toList();
    classes.sort((a, b) => naturalCompare(a.name, b.name));
    return classes;
  }

  Future<Classroom?> getClassById(int id) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.id AS id,
             c.class_name AS class_name,
             (SELECT COUNT(*) FROM students s WHERE s.class_id = c.id)
               AS student_count
      FROM classes c
      WHERE c.id = ?
    ''', [id]);
    if (rows.isEmpty) return null;
    return Classroom.fromMap(rows.first);
  }

  Future<int> insertClass(String rawName) async {
    final name = Validators.normalize(rawName);
    _requireText(name, 'The class name');
    final db = await database;
    try {
      return await db.transaction((txn) async {
        if (await _classNameExists(txn, name)) {
          throw const DuplicateClassException();
        }
        return txn.insert('classes', {'class_name': name});
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const DuplicateClassException();
      rethrow;
    }
  }

  /// Renames a class. Its students are not touched.
  Future<void> updateClass(int id, String rawName) async {
    final name = Validators.normalize(rawName);
    _requireText(name, 'The class name');
    final db = await database;
    try {
      await db.transaction((txn) async {
        if (await _classNameExists(txn, name, excludeId: id)) {
          throw const DuplicateClassException();
        }
        final changed = await txn.update(
          'classes',
          {'class_name': name},
          where: 'id = ?',
          whereArgs: [id],
        );
        if (changed == 0) throw const ClassNotFoundException();
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const DuplicateClassException();
      rethrow;
    }
  }

  /// Deletes a class. Its students are removed by ON DELETE CASCADE.
  Future<void> deleteClass(int id) async {
    final db = await database;
    final deleted = await db.delete('classes', where: 'id = ?', whereArgs: [id]);
    if (deleted == 0) throw const ClassNotFoundException();
  }

  Future<bool> _classNameExists(
    DatabaseExecutor executor,
    String name, {
    int? excludeId,
  }) async {
    // class_name uses COLLATE NOCASE, so "class 9" and "Class 9" match.
    final rows = await executor.rawQuery(
      'SELECT 1 FROM classes WHERE class_name = ? '
      '${excludeId == null ? '' : 'AND id != ?'} LIMIT 1',
      [name, if (excludeId != null) excludeId],
    );
    return rows.isNotEmpty;
  }

  // ---------------------------------------------------------------------------
  // Students
  // ---------------------------------------------------------------------------

  /// Students of one class, sorted by roll number. A non-empty [query] keeps
  /// students whose name or roll number contains it (case-insensitive).
  Future<List<Student>> getStudents(int classId, {String query = ''}) async {
    final db = await database;
    final text = query.trim();
    final rows = await db.rawQuery('''
      SELECT id, class_id, student_name, roll_number
      FROM students
      WHERE class_id = ?
      ${text.isEmpty ? '' : 'AND (instr(LOWER(student_name), LOWER(?)) > 0 OR instr(LOWER(roll_number), LOWER(?)) > 0)'}
    ''', [classId, if (text.isNotEmpty) ...[text, text]]);

    final students = rows.map(Student.fromMap).toList();
    students.sort((a, b) {
      final byRoll = naturalCompare(a.rollNumber, b.rollNumber);
      return byRoll != 0 ? byRoll : naturalCompare(a.name, b.name);
    });
    return students;
  }

  Future<int> insertStudent({
    required int classId,
    required String name,
    required String rollNumber,
  }) async {
    final studentName = Validators.normalize(name);
    final roll = Validators.normalize(rollNumber);
    _requireText(studentName, 'The student name');
    _requireText(roll, 'The roll number');

    final db = await database;
    try {
      return await db.transaction((txn) async {
        final classRows = await txn.rawQuery(
          'SELECT 1 FROM classes WHERE id = ?',
          [classId],
        );
        if (classRows.isEmpty) throw const ClassNotFoundException();

        if (await _countStudentsIn(txn, classId) >= maxStudentsPerClass) {
          throw const ClassFullException();
        }
        if (await _rollExists(txn, classId, roll)) {
          throw const DuplicateRollException();
        }
        return txn.insert('students', {
          'class_id': classId,
          'student_name': studentName,
          'roll_number': roll,
        });
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const DuplicateRollException();
      rethrow;
    }
  }

  Future<void> updateStudent({
    required int id,
    required String name,
    required String rollNumber,
  }) async {
    final studentName = Validators.normalize(name);
    final roll = Validators.normalize(rollNumber);
    _requireText(studentName, 'The student name');
    _requireText(roll, 'The roll number');

    final db = await database;
    try {
      await db.transaction((txn) async {
        final rows = await txn.rawQuery(
          'SELECT class_id FROM students WHERE id = ?',
          [id],
        );
        if (rows.isEmpty) throw const StudentNotFoundException();
        final classId = rows.first['class_id'] as int;

        if (await _rollExists(txn, classId, roll, excludeStudentId: id)) {
          throw const DuplicateRollException();
        }
        await txn.update(
          'students',
          {'student_name': studentName, 'roll_number': roll},
          where: 'id = ?',
          whereArgs: [id],
        );
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const DuplicateRollException();
      rethrow;
    }
  }

  Future<void> deleteStudent(int id) async {
    final db = await database;
    final deleted = await db.delete('students', where: 'id = ?', whereArgs: [id]);
    if (deleted == 0) throw const StudentNotFoundException();
  }

  Future<bool> _rollExists(
    DatabaseExecutor executor,
    int classId,
    String roll, {
    int? excludeStudentId,
  }) async {
    final rows = await executor.rawQuery(
      'SELECT 1 FROM students WHERE class_id = ? AND roll_number = ? '
      '${excludeStudentId == null ? '' : 'AND id != ?'} LIMIT 1',
      [classId, roll, if (excludeStudentId != null) excludeStudentId],
    );
    return rows.isNotEmpty;
  }

  void _requireText(String value, String label) {
    if (value.isEmpty) throw AppException('$label cannot be empty.');
  }
}
