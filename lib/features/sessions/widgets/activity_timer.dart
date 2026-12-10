import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../state/countdown_timer.dart';

/// Circular countdown dial.
///
/// Based on the "Animated Timer" panel of the 10-panel reference sheet
/// (V-04 panel 10, PDF page 15), the Time card of the timer/score reference
/// (V-08, PDF page 18) and the stopwatch references V-25 / V-37.
class TimerRing extends StatelessWidget {
  final double fraction;
  final String label;
  final String caption;
  final double size;
  final bool isUrgent;

  const TimerRing({
    super.key,
    required this.fraction,
    required this.label,
    this.caption = '',
    this.size = 110,
    this.isUrgent = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isUrgent ? AppColors.accentRed : AppColors.primaryBlue;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: fraction, end: fraction),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        builder: (context, value, _) => CustomPaint(
          painter: _TimerRingPainter(
            fraction: value.clamp(0.0, 1.0),
            trackColor: AppColors.divider.withValues(alpha: 0.35),
            progressColor: color,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (caption.isNotEmpty)
                  Text(
                    caption,
                    style: AppTypography.caption.copyWith(fontSize: 10),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double fraction;
  final Color trackColor;
  final Color progressColor;

  _TimerRingPainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.11;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(arcRect, 0, 6.28318, false, track);

    if (fraction <= 0) return;

    final progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = progressColor;
    canvas.drawArc(arcRect, -1.5708, 6.28318 * fraction, false, progress);
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter old) =>
      old.fraction != fraction ||
      old.progressColor != progressColor ||
      old.trackColor != trackColor;
}

/// Timer ring with start / pause / reset transport controls
/// (V-08 and V-37).
class ActivityTimer extends StatelessWidget {
  final CountdownTimer timer;
  final bool showControls;

  const ActivityTimer({
    super.key,
    required this.timer,
    this.showControls = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        final urgent = timer.remaining <= 10 && !timer.isExpired;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: urgent
                  ? AppColors.accentRed.withValues(alpha: 0.6)
                  : AppColors.primaryBlue.withValues(alpha: 0.25),
              width: urgent ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text('Time', style: AppTypography.cardTitle),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TimerRing(
                fraction: timer.fraction,
                label: timer.label,
                caption: timer.isExpired ? 'Time is up' : 'Remaining',
                size: 116,
                isUrgent: urgent,
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: timer.isExpired
                    ? Text(
                        'Time is up — submit your answer.',
                        key: const ValueKey('expired'),
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.accentRed,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : urgent
                    ? Text(
                        'Hurry up! You can do it!',
                        key: const ValueKey('urgent'),
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.accentRed,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : Text(
                        'Take your time and count carefully.',
                        key: const ValueKey('calm'),
                        textAlign: TextAlign.center,
                        style: AppTypography.caption,
                      ),
              ),
              if (showControls) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _TransportButton(
                      icon: timer.isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      label: timer.isRunning ? 'Pause' : 'Start',
                      color: AppColors.success,
                      isEnabled: !timer.isExpired,
                      onTap: timer.isRunning ? timer.pause : timer.start,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _TransportButton(
                      icon: Icons.refresh_rounded,
                      label: 'Reset',
                      color: AppColors.textSecondary,
                      isEnabled: true,
                      onTap: timer.reset,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TransportButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isEnabled;
  final VoidCallback onTap;

  const _TransportButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effective = isEnabled ? color : AppColors.disabled;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: effective.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: effective.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: effective),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: effective,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal time bar used inside compact activity cards
/// (the progress-timer bar of V-04 panel 7 and the Session 8 quiz bar).
class TimeBar extends StatelessWidget {
  final double fraction;
  final Color? color;

  const TimeBar({super.key, required this.fraction, this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: fraction.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 8,
          backgroundColor: AppColors.divider.withValues(alpha: 0.3),
          valueColor: AlwaysStoppedAnimation(
            color ??
                (fraction < 0.25 ? AppColors.accentRed : AppColors.primaryBlue),
          ),
        ),
      ),
    );
  }
}
