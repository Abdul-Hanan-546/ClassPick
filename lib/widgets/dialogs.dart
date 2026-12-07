import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../models/classroom.dart';
import '../models/student.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';

RoundedRectangleBorder get _dialogShape =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));

/// Asks the teacher to confirm an action. Returns true only when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: _dialogShape,
      icon: Icon(
        destructive ? Icons.delete_outline_rounded : Icons.help_outline_rounded,
        size: 34,
        color: destructive ? AppColors.danger : AppColors.royalBlue,
      ),
      title: Text(title, textAlign: TextAlign.center, style: AppText.title),
      content: Text(message, textAlign: TextAlign.center, style: AppText.body),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowAlignment: OverflowBarAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor:
                destructive ? AppColors.danger : AppColors.royalBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Add a class (when [classroom] is null) or rename an existing one.
/// The dialog saves to the database itself so it can show errors inline.
/// Returns true when something was saved.
Future<bool?> showClassFormDialog(
  BuildContext context, {
  Classroom? classroom,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ClassFormDialog(classroom: classroom),
  );
}

/// Add a student to [classId] (when [student] is null) or edit one.
Future<bool?> showStudentFormDialog(
  BuildContext context, {
  required int classId,
  Student? student,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _StudentFormDialog(classId: classId, student: student),
  );
}

class _DialogError extends StatelessWidget {
  const _DialogError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 18, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.danger, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Class form
// -----------------------------------------------------------------------------

class _ClassFormDialog extends StatefulWidget {
  const _ClassFormDialog({this.classroom});

  final Classroom? classroom;

  @override
  State<_ClassFormDialog> createState() => _ClassFormDialogState();
}

class _ClassFormDialogState extends State<_ClassFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController =
      TextEditingController(text: widget.classroom?.name ?? '');

  bool _saving = false;
  String? _nameError; // duplicate-name message from the database
  String? _generalError;

  bool get _isEditing => widget.classroom != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _nameError = null;
      _generalError = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final name = Validators.normalize(_nameController.text);
    final db = DatabaseHelper.instance;
    try {
      if (_isEditing) {
        await db.updateClass(widget.classroom!.id, name);
      } else {
        await db.insertClass(name);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on DuplicateClassException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = e.message;
      });
      _formKey.currentState?.validate();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _generalError = ErrorHelper.messageFor(
          e,
          fallback: 'The class could not be saved. Please try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: _dialogShape,
      title: Text(_isEditing ? 'Rename class' : 'Add class'),
      titleTextStyle: AppText.title.copyWith(fontSize: 20),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(Validators.maxClassNameLength),
              ],
              decoration: AppTheme.inputDecoration(
                label: 'Class name',
                hint: 'For example, Class 9-A',
                icon: Icons.school_rounded,
              ),
              validator: (value) => _nameError ?? Validators.className(value),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              onFieldSubmitted: (_) => _save(),
            ),
            if (_generalError != null) ...[
              const SizedBox(height: 12),
              _DialogError(_generalError!),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.royalBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _saving ? null : _save,
          child: Text(_isEditing ? 'Save changes' : 'Add class'),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Student form
// -----------------------------------------------------------------------------

class _StudentFormDialog extends StatefulWidget {
  const _StudentFormDialog({required this.classId, this.student});

  final int classId;
  final Student? student;

  @override
  State<_StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<_StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  late final TextEditingController _nameController =
      TextEditingController(text: widget.student?.name ?? '');
  late final TextEditingController _rollController =
      TextEditingController(text: widget.student?.rollNumber ?? '');

  bool _saving = false;
  String? _rollError; // duplicate roll number message from the database
  String? _generalError;
  String? _savedNote;

  bool get _isEditing => widget.student != null;

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _save({required bool addAnother}) async {
    if (_saving) return;
    setState(() {
      _rollError = null;
      _generalError = null;
      _savedNote = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final name = Validators.normalize(_nameController.text);
    final roll = Validators.normalize(_rollController.text);
    final db = DatabaseHelper.instance;

    try {
      if (_isEditing) {
        await db.updateStudent(
          id: widget.student!.id,
          name: name,
          rollNumber: roll,
        );
      } else {
        await db.insertStudent(
          classId: widget.classId,
          name: name,
          rollNumber: roll,
        );
      }
      if (!mounted) return;

      if (addAnother) {
        // Keep the dialog open for fast entry of a whole class list.
        setState(() {
          _saving = false;
          _savedNote = 'Added $name (roll no. $roll).';
          _nameController.clear();
          _rollController.text = Validators.suggestNextRoll(roll) ?? '';
        });
        _nameFocus.requestFocus();
      } else {
        Navigator.of(context).pop(true);
      }
    } on DuplicateRollException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _rollError = e.message;
      });
      _formKey.currentState?.validate();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _generalError = ErrorHelper.messageFor(
          e,
          fallback: 'The student could not be saved. Please try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: _dialogShape,
      title: Text(_isEditing ? 'Edit student' : 'Add student'),
      titleTextStyle: AppText.title.copyWith(fontSize: 20),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              focusNode: _nameFocus,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  Validators.maxStudentNameLength,
                ),
              ],
              decoration: AppTheme.inputDecoration(
                label: 'Student name',
                icon: Icons.person_rounded,
              ),
              validator: Validators.studentName,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rollController,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(Validators.maxRollNumberLength),
              ],
              decoration: AppTheme.inputDecoration(
                label: 'Roll number',
                hint: 'For example, 001',
                icon: Icons.tag_rounded,
              ),
              validator: (value) => _rollError ?? Validators.rollNumber(value),
              onChanged: (_) {
                if (_rollError != null) setState(() => _rollError = null);
              },
              onFieldSubmitted: (_) => _save(addAnother: false),
            ),
            if (_savedNote != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 18, color: AppColors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _savedNote!,
                      style: const TextStyle(
                        color: Color(0xFF0B7C76),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_generalError != null) ...[
              const SizedBox(height: 12),
              _DialogError(_generalError!),
            ],
          ],
        ),
      ),
      actionsOverflowAlignment: OverflowBarAlignment.end,
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(true),
          child: Text(_isEditing ? 'Cancel' : 'Done'),
        ),
        if (!_isEditing)
          TextButton(
            onPressed: _saving ? null : () => _save(addAnother: true),
            child: const Text('Save and add next'),
          ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.royalBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _saving ? null : () => _save(addAnother: false),
          child: Text(_isEditing ? 'Save changes' : 'Add student'),
        ),
      ],
    );
  }
}
