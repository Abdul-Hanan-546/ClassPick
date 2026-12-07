import 'dart:async';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/classroom.dart';
import '../models/student.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/ui_helpers.dart';
import '../widgets/animated_entry.dart';
import '../widgets/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_body.dart';
import '../widgets/student_card.dart';

/// The student list of one class: add, edit, delete and search.
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, required this.classroom});

  final Classroom classroom;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _db = DatabaseHelper.instance;
  final _searchController = TextEditingController();
  Timer? _debounce;

  late String _className = widget.classroom.name;
  List<Student> _students = const [];
  int _total = 0;
  bool _loading = true;
  String _query = '';
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    try {
      final current = await _db.getClassById(widget.classroom.id);
      if (!mounted || requestId != _requestId) return;
      if (current == null) {
        showAppSnackBar(context, 'This class no longer exists.', isError: true);
        Navigator.of(context).pop();
        return;
      }
      final students = await _db.getStudents(current.id, query: _query);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _className = current.name;
        _total = current.studentCount;
        _students = students;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _loading = false);
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(e, fallback: 'Students could not be loaded.'),
        isError: true,
      );
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      _query = value.trim();
      _load();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _debounce?.cancel();
    _query = '';
    setState(() {});
    _load();
  }

  Future<void> _addStudent() async {
    if (_total >= DatabaseHelper.maxStudentsPerClass) {
      showAppSnackBar(
        context,
        'This class already has the maximum of '
        '${DatabaseHelper.maxStudentsPerClass} students.',
        isError: true,
      );
      return;
    }
    await showStudentFormDialog(context, classId: widget.classroom.id);
    if (mounted) _load();
  }

  Future<void> _editStudent(Student student) async {
    final saved = await showStudentFormDialog(
      context,
      classId: widget.classroom.id,
      student: student,
    );
    if (!mounted) return;
    await _load();
    if (mounted && saved == true) showAppSnackBar(context, 'Student updated.');
  }

  Future<void> _deleteStudent(Student student) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete ${student.name}?',
      message: 'This removes the student (roll no. ${student.rollNumber}) '
          'from $_className.',
      confirmLabel: 'Delete student',
    );
    if (!confirmed || !mounted) return;

    try {
      await _db.deleteStudent(student.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Student deleted.');
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(e, fallback: 'The student could not be deleted.'),
        isError: true,
      );
    }
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);
    final showSearch = _total > 0 || _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(_className)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStudent,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add student'),
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
              child: _SummaryBar(total: _total),
            ),
            if (showSearch)
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: AppTheme.inputDecoration(
                    label: 'Search by name or roll number',
                    icon: Icons.search_rounded,
                  ).copyWith(
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: _clearSearch,
                          ),
                  ),
                ),
              ),
            Expanded(child: _buildList(pad)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(double pad) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_students.isEmpty) {
      if (_query.isNotEmpty) {
        return const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No matching students',
          message: 'Check the name or roll number and try again.',
        );
      }
      return EmptyState(
        icon: Icons.person_add_alt_1_rounded,
        title: 'No students yet',
        message: 'Add students to $_className to start picking at random.',
        actionLabel: 'Add student',
        actionIcon: Icons.person_add_alt_1_rounded,
        onAction: _addStudent,
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(pad, 4, pad, 96),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnimatedEntry(
            key: ValueKey('student-${student.id}-${student.name}-${student.rollNumber}'),
            index: index,
            durationMs: 300,
            child: StudentCard(
              student: student,
              onEdit: () => _editStudent(student),
              onDelete: () => _deleteStudent(student),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    const max = DatabaseHelper.maxStudentsPerClass;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.skyBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.people_alt_rounded, color: AppColors.royalBlue, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Total: ${studentCountLabel(total)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.title.copyWith(fontSize: 15.5),
            ),
          ),
          Text('$total of $max', style: AppText.caption),
        ],
      ),
    );
  }
}
