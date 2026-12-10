import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../utils/chemistry_text.dart';

enum FeedbackKind { correct, incorrect, info }

/// Correct / incorrect feedback card.
///
/// Based on panel 5 of the master reference sheet (V-04, PDF page 15): a green
/// "Correct!" card with a Next button, and a red "Not quite." card with a Show
/// Hint button.
class FeedbackBanner extends StatelessWidget {
  final FeedbackKind kind;
  final String message;
  final String? explanation;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool animate;

  const FeedbackBanner({
    super.key,
    required this.kind,
    required this.message,
    this.explanation,
    this.actionLabel,
    this.onAction,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final (Color accentColor, Color textColor, IconData icon) = switch (kind) {
      FeedbackKind.correct => (
        AppColors.success,
        AppColors.successDark,
        Icons.check_circle_rounded,
      ),
      FeedbackKind.incorrect => (
        AppColors.accentRed,
        AppColors.errorDark,
        Icons.cancel_rounded,
      ),
      FeedbackKind.info => (
        AppColors.primaryBlue,
        AppColors.darkBlue,
        Icons.info_rounded,
      ),
    };

    final content = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: textColor, size: 30),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: AppTypography.cardTitle.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (explanation != null && explanation!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    explanation!,
                    style: AppTypography.bodySecondary.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onAction,
                      icon: Icon(
                        kind == FeedbackKind.incorrect
                            ? Icons.lightbulb_rounded
                            : Icons.arrow_forward_rounded,
                        size: 16,
                        color: textColor,
                      ),
                      label: Text(
                        actionLabel!,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (!animate) return content;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.92 + 0.08 * value, child: child),
      ),
      child: content,
    );
  }
}

/// Small status pill, e.g. the "Unbalanced" / "Balanced" markers of
/// V-04 panels 3 and 4.
class StatusPill extends StatelessWidget {
  final String label;
  final bool isPositive;
  final bool showIcon;

  const StatusPill({
    super.key,
    required this.label,
    required this.isPositive,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isPositive ? AppColors.success : AppColors.accentRed;
    final textColor = isPositive
        ? AppColors.successDark
        : AppColors.errorDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              isPositive ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 14,
              color: textColor,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// High-contrast pill for secondary step / item progress counters on the
/// blue gradient background (replaces naked white text to ensure WCAG AAA).
class ProgressCounterPill extends StatelessWidget {
  final String label;

  const ProgressCounterPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: AppColors.darkBlue,
        ),
      ),
    );
  }
}

/// Row of pill buttons (Hint / Check Answer / Reset / Next Challenge) built
/// from the PDF's control references V-19, V-22, V-23 and V-07.
class PillButtonRow extends StatelessWidget {
  final List<PillAction> actions;

  const PillButtonRow({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    if (actions.length == 1) {
      return _PillButton(action: actions.single, expanded: true);
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.center,
      children: [
        for (final action in actions)
          _PillButton(action: action, expanded: false),
      ],
    );
  }
}

class PillAction {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;

  const PillAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.primaryBlue,
  });
}

class _PillButton extends StatelessWidget {
  final PillAction action;
  final bool expanded;

  const _PillButton({required this.action, required this.expanded});

  @override
  Widget build(BuildContext context) {
    final enabled = action.onPressed != null;
    final color = enabled ? action.color : AppColors.disabled;

    final child = Semantics(
      button: true,
      enabled: enabled,
      label: action.label,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: action.onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(action.icon, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    action.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// A chemical formula with every occurrence of one symbol highlighted.
///
/// Used during guided explanations so the element currently being discussed
/// stands out (V-02, the colour-coded equation labels).
class HighlightedFormula extends StatelessWidget {
  final String rawFormula;
  final String? highlightSymbol;
  final double fontSize;

  const HighlightedFormula({
    super.key,
    required this.rawFormula,
    this.highlightSymbol,
    this.fontSize = 26,
  });

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: AppColors.darkBlue,
    );
    final pretty = prettyFormula(rawFormula);

    if (highlightSymbol == null || pretty.isEmpty) {
      return Text(pretty, style: base);
    }

    final symbol = highlightSymbol!;
    final spans = <TextSpan>[];
    var index = 0;

    while (index < pretty.length) {
      final next = pretty.indexOf(symbol, index);
      if (next < 0) {
        spans.add(TextSpan(text: pretty.substring(index), style: base));
        break;
      }
      if (next > index) {
        spans.add(TextSpan(text: pretty.substring(index, next), style: base));
      }
      spans.add(
        TextSpan(
          text: symbol,
          style: base.copyWith(
            color: AppColors.accentRed,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.accentRed,
          ),
        ),
      );
      index = next + symbol.length;
    }

    return Text.rich(TextSpan(children: spans));
  }
}
