import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../widgets/app_card.dart';
import '../widgets/app_logo.dart';
import '../widgets/responsive_body.dart';
import 'classes_screen.dart';
import 'random_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper.instance;
  int? _classCount;
  int? _studentCount;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final classes = await _db.countClasses();
      final students = await _db.countAllStudents();
      if (!mounted) return;
      setState(() {
        _classCount = classes;
        _studentCount = students;
      });
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ErrorHelper.messageFor(e, fallback: 'Your data could not be loaded.'),
        isError: true,
      );
    }
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(AppRoute.slide<void>(page));
    if (mounted) _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 28),
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 56),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'ClassPick',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title.copyWith(fontSize: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Welcome back', style: AppText.headline),
                  const SizedBox(height: 6),
                  const Text(
                    'Pick students fairly, in a few taps.',
                    style: AppText.body,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.school_rounded,
                          value: _classCount,
                          label: 'Classes',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people_alt_rounded,
                          value: _studentCount,
                          label: 'Students',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _RandomHeroCard(
                    onTap: () => _open(const RandomSelectionScreen()),
                  ),
                  const SizedBox(height: 24),
                  const Text('Manage', style: AppText.title),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.class_rounded,
                    title: 'Manage classes',
                    subtitle: 'Add, rename or delete classes',
                    onTap: () => _open(const ClassesScreen()),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.groups_rounded,
                    title: 'Manage students',
                    subtitle: 'Edit the student list of a class',
                    onTap: () => _open(const ClassesScreen(studentsMode: true)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final int? value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.skyBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: AppColors.royalBlue),
          ),
          const SizedBox(height: 12),
          Text(
            value?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          Text(label, style: AppText.caption),
        ],
      ),
    );
  }
}

/// The most prominent element on the dashboard.
class _RandomHeroCard extends StatelessWidget {
  const _RandomHeroCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      gradient: AppColors.heroGradient,
      shadows: AppShadows.hero,
      radius: 24,
      padding: const EdgeInsets.all(22),
      splashColor: const Color(0x22FFFFFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.casino_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 18),
          const Text(
            'Random student selection',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose a class, set how many students, and let ClassPick decide.',
            style: TextStyle(fontSize: 14.5, color: Color(0xCCFFFFFF), height: 1.4),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Start selecting',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 20, color: AppColors.navy),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.tealSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF0B7C76)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
