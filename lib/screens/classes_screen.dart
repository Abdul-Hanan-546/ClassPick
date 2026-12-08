import 'dart:async';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/classroom.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/ui_helpers.dart';
import '../widgets/animated_entry.dart';
import '../widgets/class_card.dart';
import '../widgets/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_body.dart';
import 'students_screen.dart';

/// Lists all classes. In [studentsMode] it is the entry point of
/// "Manage students": the teacher picks a class and opens its student list.
class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key, this.studentsMode = false});

  final bool studentsMode;

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  final _db = DatabaseHelper.instance;
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<Classroom> _classes = const [];
  bool _loading = true;
  bool _hasAnyClasses = false;
  String _query = '';
  int _requestId = 0; // ignores answers from outdated searches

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
      final result = await _db.getClasses(query: _query);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _classes = result;
        _loading = false;
        if (_query.isEmpty) _hasAnyClasses = result.isNotEmpty;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _loading = false);
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(e, fallback: 'Classes could not be loaded.'),
        isError: true,
      );
    }
  }

  void _onSearchChanged(String value) {
    setState(() {}); // refreshes the clear button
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

  Future<void> _addClass() async {
    final saved = await showClassFormDialog(context);
    if (!mounted) return;
    await _load();
    if (!mounted) return;
    if (saved == true) showAppSnackBar(context, 'Class added.');
  }

  Future<void> _renameClass(Classroom classroom) async {
    final saved = await showClassFormDialog(context, classroom: classroom);
    if (!mounted) return;
    await _load();
    if (!mounted) return;
    if (saved == true) showAppSnackBar(context, 'Class renamed.');
  }

  Future<void> _deleteClass(Classroom classroom) async {
    final message = classroom.studentCount == 0
        ? 'This class will be permanently deleted.'
        : 'This permanently deletes the class and its '
            '${studentCountLabel(classroom.studentCount)}. '
            'You cannot undo this.';
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete "${classroom.name}"?',
      message: message,
      confirmLabel: 'Delete class',
    );
    if (!confirmed || !mounted) return;

    try {
      await _db.deleteClass(classroom.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Class deleted.');
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(e, fallback: 'The class could not be deleted.'),
        isError: true,
      );
    }
    if (mounted) _load();
  }

  Future<void> _openStudents(Classroom classroom) async {
    await Navigator.of(context).push(
      AppRoute.slide<void>(StudentsScreen(classroom: classroom)),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);
    final showSearch = _hasAnyClasses || _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.studentsMode ? 'Manage students' : 'Manage classes'),
      ),
      // "Add class" lives only in Manage classes. Manage students opens a
      // class and adds students inside it.
      floatingActionButton: widget.studentsMode
          ? null
          : FloatingActionButton.extended(
              onPressed: _addClass,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add class'),
            ),
      body: ResponsiveBody(
        child: Column(
          children: [
            if (widget.studentsMode && _hasAnyClasses)
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose a class to add or edit its students.',
                    style: AppText.body,
                  ),
                ),
              ),
            if (showSearch)
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: AppTheme.inputDecoration(
                    label: 'Search classes',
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
    if (_classes.isEmpty) {
      if (_query.isNotEmpty) {
        return const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No matching classes',
          message: 'Try a different name.',
        );
      }
      return EmptyState(
        icon: Icons.school_rounded,
        title: 'No classes yet',
        message: widget.studentsMode
            ? 'First add a class from "Manage classes", then come back '
                'here to add its students.'
            : 'Tap "Add class" below to create your first class.',
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(pad, 4, pad, 96),
      itemCount: _classes.length,
      itemBuilder: (context, index) {
        final classroom = _classes[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AnimatedEntry(
            key: ValueKey('class-${classroom.id}-${classroom.name}'),
            index: index,
            durationMs: 320,
            child: ClassCard(
              classroom: classroom,
              onTap: () => _openStudents(classroom),
              onEdit: widget.studentsMode ? null : () => _renameClass(classroom),
              onDelete:
                  widget.studentsMode ? null : () => _deleteClass(classroom),
            ),
          ),
        );
      },
    );
  }
}
