import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';

/// One stage of the "Levels / Stages" rail (V-27, PDF page 31).
class SessionStage {
  final int number;
  final String title;
  final String blurb;

  const SessionStage({
    required this.number,
    required this.title,
    required this.blurb,
  });
}

/// The five stages the source describes, from "Get familiar with the basics"
/// through "Master the topic!".
const List<SessionStage> defaultSessionStages = [
  SessionStage(number: 1, title: 'Get familiar\nwith the basics', blurb: ''),
  SessionStage(number: 2, title: 'Build your\nskills', blurb: ''),
  SessionStage(
    number: 3,
    title: 'Put your knowledge\ninto practice',
    blurb: '',
  ),
  SessionStage(number: 4, title: 'Tackle new\nchallenges', blurb: ''),
  SessionStage(number: 5, title: 'Master the\ntopic!', blurb: ''),
];

/// Levels / Stages rail — five medals joined by chevrons.
class StageRail extends StatelessWidget {
  final int currentStage;
  final List<SessionStage> stages;

  const StageRail({
    super.key,
    this.currentStage = 1,
    this.stages = defaultSessionStages,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Levels / Stages',
              style: AppTypography.cardTitle.copyWith(fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            // Below ~360 logical pixels the five medals become a scroll strip
            // so nothing clips on the smallest supported viewport.
            if (constraints.maxWidth < 360) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < stages.length; i++) ...[
                      _StageMedal(
                        stage: stages[i],
                        isCurrent: stages[i].number == currentStage,
                        isDone: stages[i].number < currentStage,
                      ),
                      if (i != stages.length - 1)
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.disabled,
                        ),
                    ],
                  ],
                ),
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < stages.length; i++) ...[
                  Expanded(
                    child: _StageMedal(
                      stage: stages[i],
                      isCurrent: stages[i].number == currentStage,
                      isDone: stages[i].number < currentStage,
                    ),
                  ),
                  if (i != stages.length - 1)
                    const Padding(
                      padding: EdgeInsets.only(top: 28),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.disabled,
                        size: 18,
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StageMedal extends StatelessWidget {
  final SessionStage stage;
  final bool isCurrent;
  final bool isDone;

  const _StageMedal({
    required this.stage,
    required this.isCurrent,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    if (isDone) {
      color = AppColors.success;
    } else if (isCurrent) {
      color = AppColors.darkBlue;
    } else {
      color = const Color(0xFF546E7A);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: isDone || isCurrent ? 0.18 : 0.1),
            border: Border.all(color: color, width: isCurrent ? 2.5 : 1.5),
          ),
          child: isDone
              ? Icon(Icons.check_rounded, color: color, size: 22)
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      stage.number,
                      (_) => Icon(Icons.star_rounded, size: 12, color: color),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          'Stage ${stage.number}',
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stage.title,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(fontSize: 10, height: 1.25),
        ),
      ],
    );
  }
}
