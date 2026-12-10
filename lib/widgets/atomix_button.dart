import 'package:flutter/material.dart';
import '../core/audio/audio_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_radius.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_typography.dart';
import '../core/constants/app_shadows.dart';

enum ButtonType { primary, secondary, outline, text }

class AtomixButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonType type;
  final IconData? icon;

  const AtomixButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
  });

  @override
  State<AtomixButton> createState() => _AtomixButtonState();
}

class _AtomixButtonState extends State<AtomixButton> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.onPressed != null) {
      AudioController.instance.playSfx(SfxType.buttonTap);
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null;

    Color backgroundColor;
    Color textColor;
    BorderSide? border;
    List<BoxShadow>? shadow;

    switch (widget.type) {
      case ButtonType.primary:
        backgroundColor = isDisabled
            ? AppColors.disabledButtonBg
            : AppColors.primaryBlue;
        textColor = isDisabled
            ? AppColors.disabledButtonFg
            : AppColors.textInverse;
        shadow = isDisabled ? null : AppShadows.buttonElevation;
        break;
      case ButtonType.secondary:
        backgroundColor = isDisabled
            ? AppColors.disabledButtonBg
            : AppColors.secondaryBlue;
        textColor = isDisabled
            ? AppColors.disabledButtonFg
            : AppColors.textInverse;
        break;
      case ButtonType.outline:
        backgroundColor = Colors.transparent;
        textColor = isDisabled
            ? AppColors.disabledButtonFg
            : AppColors.primaryBlue;
        border = BorderSide(color: textColor, width: 2);
        break;
      case ButtonType.text:
        backgroundColor = Colors.transparent;
        textColor = isDisabled
            ? AppColors.disabledButtonFg
            : AppColors.primaryBlue;
        break;
    }

    Widget content = Text(
      widget.label,
      style: AppTypography.buttonText.copyWith(color: textColor),
    );

    if (widget.icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, color: textColor, size: 20),
          const SizedBox(width: AppSpacing.sm),
          content,
        ],
      );
    }

    return Semantics(
      button: true,
      enabled: !isDisabled,
      label: widget.label,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: border != null ? Border.fromBorderSide(border) : null,
              boxShadow: _isPressed ? null : shadow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isDisabled ? null : _handleTap,
                onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
                onTapUp: isDisabled ? null : (_) => setState(() => _isPressed = false),
                onTapCancel: isDisabled ? null : () => setState(() => _isPressed = false),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Center(child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
