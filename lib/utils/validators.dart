/// Input validation shared by the forms and the selection screen.
class Validators {
  Validators._();

  static const int maxClassNameLength = 40;
  static const int maxStudentNameLength = 60;
  static const int maxRollNumberLength = 20;

  /// Trims the text and collapses repeated whitespace into single spaces.
  static String normalize(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String? className(String? value) {
    final text = normalize(value ?? '');
    if (text.isEmpty) return 'Enter a class name.';
    if (text.length > maxClassNameLength) {
      return 'Use $maxClassNameLength characters or fewer.';
    }
    return null;
  }

  static String? studentName(String? value) {
    final text = normalize(value ?? '');
    if (text.isEmpty) return 'Enter the student name.';
    if (text.length > maxStudentNameLength) {
      return 'Use $maxStudentNameLength characters or fewer.';
    }
    return null;
  }

  static String? rollNumber(String? value) {
    final text = normalize(value ?? '');
    if (text.isEmpty) return 'Enter the roll number.';
    if (text.length > maxRollNumberLength) {
      return 'Use $maxRollNumberLength characters or fewer.';
    }
    return null;
  }

  /// Validates "how many students to select" against [available] students.
  static String? selectionCount(String? value, int available) {
    final text = (value ?? '').trim();
    if (available < 1) return 'This class has no students to select.';
    if (text.isEmpty) return 'Enter how many students to select.';
    final number = int.tryParse(text);
    if (number == null) return 'Enter a whole number, like 5.';
    if (number < 1) return 'Select at least 1 student.';
    if (number > available) {
      final noun = available == 1 ? 'student' : 'students';
      return 'This class has only $available $noun. Enter $available or fewer.';
    }
    return null;
  }

  /// Suggests the roll number that follows [roll] ("007" -> "008",
  /// "A-12" -> "A-13"). Returns null when [roll] does not end in digits.
  static String? suggestNextRoll(String roll) {
    final match = RegExp(r'^(.*?)(\d+)$').firstMatch(roll.trim());
    if (match == null) return null;
    final prefix = match.group(1)!;
    final digits = match.group(2)!;
    final next = (BigInt.parse(digits) + BigInt.one)
        .toString()
        .padLeft(digits.length, '0');
    return '$prefix$next';
  }
}
