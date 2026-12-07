import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../utils/app_exceptions.dart';
import '../utils/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../widgets/app_logo.dart';
import '../widgets/custom_button.dart';
import 'home_screen.dart';

/// Shown on every launch. Stays for about 1.3 seconds and only moves on once
/// the database is ready.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _fade = curved;
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(curved);
    _controller.forward();
    _boot();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    final minimumDuration = Future<void>.delayed(
      const Duration(milliseconds: 1300),
    );
    String? error;
    try {
      await DatabaseHelper.instance.init();
    } catch (e) {
      error = ErrorHelper.messageFor(
        e,
        fallback: 'ClassPick could not open its database. '
            'Check that your phone has free storage, then try again.',
      );
    }
    await minimumDuration;
    if (!mounted) return;

    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pushReplacement(AppRoute.fade(const HomeScreen()));
  }

  void _retry() {
    setState(() => _error = null);
    _boot();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Color(0xFFE9F2FF)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: const AppLogo(size: 190),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeTransition(
                      opacity: _fade,
                      child: Column(
                        children: [
                          const Text(
                            'ClassPick',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _error == null
                                ? 'Random student selection'
                                : _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: _error == null
                                  ? AppColors.textSecondary
                                  : AppColors.danger,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 24),
                      CustomButton(
                        label: 'Try again',
                        icon: Icons.refresh_rounded,
                        expanded: false,
                        onPressed: _retry,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
