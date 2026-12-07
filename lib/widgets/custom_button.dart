import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

enum ButtonVariant { primary, secondary, danger }

/// Rounded button with depth, a loading state and press feedback.
/// Pass `onPressed: null` to disable it.
class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.expanded = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonVariant variant;
  final bool isLoading;
  final bool expanded;
  final bool compact;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final radius = BorderRadius.circular(16);

    Color foreground;
    BoxDecoration decoration;

    if (!enabled && !widget.isLoading) {
      foreground = widget.variant == ButtonVariant.secondary
          ? AppColors.textSecondary
          : Colors.white;
      decoration = BoxDecoration(
        color: widget.variant == ButtonVariant.secondary
            ? Colors.white
            : AppColors.disabled,
        borderRadius: radius,
        border: widget.variant == ButtonVariant.secondary
            ? Border.all(color: AppColors.border, width: 1.4)
            : null,
      );
    } else {
      switch (widget.variant) {
        case ButtonVariant.primary:
          foreground = Colors.white;
          decoration = BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: radius,
            boxShadow: AppShadows.button,
          );
        case ButtonVariant.secondary:
          foreground = AppColors.royalBlue;
          decoration = BoxDecoration(
            color: Colors.white,
            borderRadius: radius,
            border: Border.all(color: AppColors.skyBlueDeep, width: 1.4),
            boxShadow: AppShadows.soft,
          );
        case ButtonVariant.danger:
          foreground = Colors.white;
          decoration = BoxDecoration(
            color: AppColors.danger,
            borderRadius: radius,
            boxShadow: AppShadows.soft,
          );
      }
    }

    final height = widget.compact ? 48.0 : 56.0;
    final fontSize = widget.compact ? 14.5 : 16.0;
    final iconSize = widget.compact ? 20.0 : 22.0;
    final showLeading = widget.isLoading || widget.icon != null;

    return AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: Container(
        height: height,
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? widget.onPressed : null,
            splashColor: foreground == Colors.white
                ? const Color(0x33FFFFFF)
                : const Color(0x1A1D5FE0),
            highlightColor: Colors.transparent,
            onHighlightChanged: (value) {
              if (enabled) setState(() => _pressed = value);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize:
                    widget.expanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading)
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: foreground,
                      ),
                    )
                  else if (widget.icon != null)
                    Icon(widget.icon, color: foreground, size: iconSize),
                  if (showLeading) const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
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
