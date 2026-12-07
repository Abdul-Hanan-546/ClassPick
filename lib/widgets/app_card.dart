import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Rounded card with a soft shadow, ripple and a slight press-down effect.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.color = Colors.white,
    this.borderColor,
    this.radius = 20,
    this.shadows = AppShadows.card,
    this.splashColor = const Color(0x1A1D5FE0),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color color;
  final Color? borderColor;
  final double radius;
  final List<BoxShadow> shadows;
  final Color splashColor;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(widget.radius);
    final tappable = widget.onTap != null;

    return AnimatedScale(
      scale: _pressed && tappable ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          color: widget.gradient == null ? widget.color : null,
          gradient: widget.gradient,
          borderRadius: borderRadius,
          border: widget.borderColor == null
              ? null
              : Border.all(color: widget.borderColor!, width: 1.6),
          boxShadow: widget.shadows,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: widget.onTap,
            splashColor: widget.splashColor,
            highlightColor: Colors.transparent,
            onHighlightChanged: (value) {
              if (tappable) setState(() => _pressed = value);
            },
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}
