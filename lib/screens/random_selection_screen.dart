import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../models/classroom.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/random_selector.dart';
import '../utils/ui_helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_card.dart';
import '../widgets/class_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_body.dart';
import 'result_screen.dart';
import 'students_screen.dart';

/// Step by step: choose a class, choose how many students, generate.
class RandomSelectionScreen extends StatefulWidget {
  const RandomSelectionScreen({super.key});

  @override
  State<RandomSelectionScreen> createState() => _RandomSelectionScreenState();
}

class _RandomSelectionScreenState extends State<RandomSelectionScreen> {
  final _db = DatabaseHelper.instance;
  final _countController = TextEditingController(text: '1');
  final _scrollController = ScrollController();
  final _panelKey = GlobalKey();

  List<Classroom> _classes = const [];
  Classroom? _selected;
  bool _loading = true;
  bool _generating = false;
  String? _countError;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void dispose() {
    _countController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    try {
      final result = await _db.getClasses();
      if (!mounted) return;

      // Keep the current choice if that class still exists.
      Classroom? stillThere;
      for (final classroom in result) {
        if (classroom.id == _selected?.id) stillThere = classroom;
      }
      setState(() {
        _classes = result;
        _selected = stillThere;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(e, fallback: 'Classes could not be loaded.'),
        isError: true,
      );
    }
  }

  void _selectClass(Classroom classroom) {
    setState(() {
      _selected = classroom;
      _countError = null;
      _countController.text = classroom.studentCount > 0 ? '1' : '';
    });
    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final panelContext = _panelKey.currentContext;
      if (panelContext == null || !panelContext.mounted) return;
      Scrollable.ensureVisible(
        panelContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  int? get _currentCount => int.tryParse(_countController.text.trim());

  int _clamp(int value, int low, int high) {
    if (value < low) return low;
    if (value > high) return high;
    return value;
  }

  void _setCount(int value) {
    final text = value.toString();
    setState(() {
      _countController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      _countError = null;
    });
  }

  void _increment(int max) {
    _setCount(_clamp((_currentCount ?? 0) + 1, 1, max));
  }

  void _decrement(int max) {
    _setCount(_clamp((_currentCount ?? 2) - 1, 1, max));
  }

  Future<void> _generate() async {
    final selected = _selected;
    if (selected == null || _generating) return;

    FocusScope.of(context).unfocus();
    setState(() => _generating = true);

    try {
      // Always work from the current list in the database, never from a
      // cached copy, so every round is a fresh draw from the whole class.
      final current = await _db.getClassById(selected.id);
      if (!mounted) return;
      if (current == null) {
        showAppSnackBar(context, 'This class no longer exists.', isError: true);
        setState(() => _selected = null);
        await _loadClasses();
        return;
      }

      final students = await _db.getStudents(current.id);
      if (!mounted) return;
      if (students.isEmpty) {
        showAppSnackBar(
          context,
          'This class has no students. Add students first.',
          isError: true,
        );
        await _loadClasses();
        return;
      }

      final error = Validators.selectionCount(
        _countController.text,
        students.length,
      );
      if (error != null) {
        setState(() => _countError = error);
        return;
      }

      final count = int.parse(_countController.text.trim());
      final picked = RandomSelector.pick(students, count);

      await Navigator.of(context).push(
        AppRoute.slide<void>(
          ResultScreen(
            classroom: current,
            count: count,
            initialStudents: picked,
          ),
        ),
      );
      if (mounted) await _loadClasses();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(
          e,
          fallback: 'Students could not be selected. Please try again.',
        ),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _openStudents(Classroom classroom) async {
    await Navigator.of(context).push(
      AppRoute.slide<void>(StudentsScreen(classroom: classroom)),
    );
    if (mounted) _loadClasses();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Random selection')),
      body: ResponsiveBody(child: _buildBody(pad)),
    );
  }

  Widget _buildBody(double pad) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_classes.isEmpty) {
      return const EmptyState(
        icon: Icons.school_rounded,
        title: 'No classes yet',
        message: 'Go back and open Manage classes to add a class and its '
            'students first.',
      );
    }

    final selected = _selected;

    return ListView(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(pad, 4, pad, 32),
      children: [
        const Text('Choose a class', style: AppText.title),
        const SizedBox(height: 4),
        const Text('Students are picked from the class you select.',
            style: AppText.body),
        const SizedBox(height: 14),
        for (final classroom in _classes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ClassCard(
              classroom: classroom,
              selected: classroom.id == selected?.id,
              onTap: () => _selectClass(classroom),
            ),
          ),
        if (selected != null) ...[
          const SizedBox(height: 8),
          KeyedSubtree(key: _panelKey, child: _buildSelectionPanel(selected)),
        ],
      ],
    );
  }

  Widget _buildSelectionPanel(Classroom selected) {
    final max = selected.studentCount;

    if (max == 0) {
      return AppCard(
        color: AppColors.skyBlue,
        shadows: const [],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(selected.name, style: AppText.title),
            const SizedBox(height: 6),
            const Text(
              'This class has no students yet. Add students before you '
              'select at random.',
              style: AppText.body,
            ),
            const SizedBox(height: 16),
            CustomButton(
              label: 'Add students',
              icon: Icons.person_add_alt_1_rounded,
              compact: true,
              onPressed: () => _openStudents(selected),
            ),
          ],
        ),
      );
    }

    final current = _currentCount;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(selected.name, style: AppText.title.copyWith(fontSize: 19)),
          const SizedBox(height: 2),
          Text(
            '${studentCountLabel(max)} registered',
            style: AppText.caption,
          ),
          const SizedBox(height: 20),
          const Text(
            'How many students do you want to select?',
            style: AppText.title,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _StepperButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Select one fewer',
                  onTap: (current != null && current <= 1)
                      ? null
                      : () => _decrement(max),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _countController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                  decoration: AppTheme.inputDecoration(
                    label: 'Number of students',
                    errorText: _countError,
                  ),
                  onChanged: (text) {
                    setState(() {
                      _countError = text.trim().isEmpty
                          ? null
                          : Validators.selectionCount(text, max);
                    });
                  },
                  onSubmitted: (_) => _generate(),
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _StepperButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Select one more',
                  onTap: (current != null && current >= max)
                      ? null
                      : () => _increment(max),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            max == 1
                ? 'This class has 1 student, so you can select 1.'
                : 'Choose any number from 1 to $max.',
            style: AppText.caption,
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: 'Generate students',
            icon: Icons.casino_rounded,
            isLoading: _generating,
            onPressed: _generate,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? AppColors.skyBlue : AppColors.background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              icon,
              color: enabled ? AppColors.royalBlue : AppColors.disabled,
            ),
          ),
        ),
      ),
    );
  }
}
