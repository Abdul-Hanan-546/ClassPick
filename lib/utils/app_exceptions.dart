import 'package:flutter/foundation.dart';

/// An error whose [message] is safe and clear enough to show to the teacher.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DuplicateClassException extends AppException {
  const DuplicateClassException([
    super.message = 'A class with this name already exists. Choose a different name.',
  ]);
}

class DuplicateRollException extends AppException {
  const DuplicateRollException([
    super.message = 'This roll number is already used in this class.',
  ]);
}

class ClassFullException extends AppException {
  const ClassFullException([
    super.message = 'This class already has the maximum of 200 students.',
  ]);
}

class ClassNotFoundException extends AppException {
  const ClassNotFoundException([
    super.message = 'This class no longer exists.',
  ]);
}

class StudentNotFoundException extends AppException {
  const StudentNotFoundException([
    super.message = 'This student no longer exists.',
  ]);
}

class ErrorHelper {
  ErrorHelper._();

  /// Turns any error into text that is safe to show. Technical details are
  /// printed to the debug console only and never reach the teacher.
  static String messageFor(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is AppException) return error.message;
    debugPrint('ClassPick error: $error');
    return fallback;
  }
}
