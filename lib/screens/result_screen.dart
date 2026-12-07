import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/classroom.dart';
import '../models/student.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/random_selector.dart';
import '../utils/ui_helpers.dart';
import '../widgets/animated_entry.dart';
import '../widgets/custom_button.dart';
import '../widgets/responsive_body.dart';
import '../widgets/student_card.dart';

/// Shows the students picked in one round. "Generate again" starts a brand
/// new draw from the complete current class list; earlier results are never
/// excluded.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.classroom,
    required this.count,
    required this.initialStudents,
  });

  final Classroom classroom;
  final int count;
  final List<Student> initialStudents;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _db = DatabaseHelper.instance;
  final _scrollController = ScrollController();

  late List<Student> _students = widget.initialStudents;
  late String _className = widget.classroom.name;
  int _round = 0; // changes with every draw so the reveal animation replays
  bool _busy = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Leaves this screen and tells the teacher why.
  void _leaveWith(String message) {
    showAppSnackBar(context, message, isError: true);
    Navigator.of(context).pop();
  }

  Future<void> _generateAgain() async {
    if (_busy) return;
    setState(() => _busy = true);

    try {
      final current = await _db.getClassById(widget.classroom.id);
      if (!mounted) return;
      if (current == null) {
        _leaveWith('This class no longer exists.');
        return;
      }

      final students = await _db.getStudents(current.id);
      if (!mounted) return;
      if (students.isEmpty) {
        _leaveWith('This class has no students. Add students first.');
        return;
      }
      if (widget.count > students.length) {
        _leaveWith(
          'This class now has only ${students.length} students. '
          'Choose a smaller number.',
        );
        return;
      }

      final picked = RandomSelector.pick(students, widget.count);
      setState(() {
        _students = picked;
        _className = current.name;
        _round++;
      });
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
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
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Selected students')),
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
              child: _ResultHeader(
                className: _className,
                selected: _students.length,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
                itemCount: _students.length,
                itemBuilder: (context, index) {
                  final student = _students[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnimatedEntry(
                      key: ValueKey('round-$_round-${student.id}'),
                      index: index,
                      child: StudentCard(
                        student: student,
                        position: index + 1,
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(pad, 14, pad, 14 + bottomInset),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x140B1F4B),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomButton(
                    label: 'Generate again',
                    icon: Icons.shuffle_rounded,
                    isLoading: _busy,
                    onPressed: _generateAgain,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          label: 'Back to classes',
                          icon: Icons.arrow_back_rounded,
                          variant: ButtonVariant.secondary,
                          compact: true,
                          onPressed: _busy
                              ? null
                              : () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomButton(
                          label: 'Back to home',
                          icon: Icons.home_rounded,
                          variant: ButtonVariant.secondary,
                          compact: true,
                          onPressed: _busy
                              ? null
                              : () => Navigator.of(context)
                                  .popUntil((route) => route.isFirst),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultHeader extends StatelessWidget {
  const _ResultHeader({required this.className, required this.selected});

  final String className;
  final int selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.hero,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Class',
                  style: TextStyle(fontSize: 13, color: Color(0xB3FFFFFF)),
                ),
                const SizedBox(height: 2),
                Text(
                  className,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  '$selected',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  selected == 1 ? 'student' : 'students',
                  style: const TextStyle(fontSize: 12, color: Color(0xCCFFFFFF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
