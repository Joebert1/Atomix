import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/storage/local_progress_storage.dart';
import '../../../features/progress/data/progress_repository.dart';
import '../../../features/progress/state/progress_controller.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/atomix_background.dart';
import '../models/tpi_session.dart';
import '../state/session_controller.dart';
import '../widgets/session_progress_rail.dart';
import 'activities/activity_host.dart';

/// Hosts one Technological/Pedagogical Innovation session.
///
/// The shell owns navigation between the four activities and the progress
/// rail; each activity renders itself through [ActivityHost].
class SessionScreen extends StatefulWidget {
  final TpiSession session;

  /// Optional controller, mainly so integration tests can drive the same
  /// instance the screen renders from.
  final SessionController? controller;

  const SessionScreen({super.key, required this.session, this.controller});

  static Route<void> route(TpiSession session) =>
      MaterialPageRoute<void>(builder: (_) => SessionScreen(session: session));

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final SessionController _controller;
  late final bool _ownsController = widget.controller == null;

  @override
  void initState() {
    super.initState();
    ProgressController.instance.init(
      ProgressRepository(LocalProgressStorage()),
    );
    _controller =
        widget.controller ??
        SessionController(
          widget.session,
          progress: ProgressController.instance,
        );
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    // Only dispose a controller this screen created.
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final activity = _controller.activity;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppHeader(
        title: 'Session ${session.number}',
        showLogo: false,
        showBackButton: true,
        showAudioSettings: true,
      ),
      body: AtomixBackground(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xl + MediaQuery.paddingOf(context).bottom + 16,
                ),
                children: [
                  _SessionTitle(session: session),
                  const SizedBox(height: AppSpacing.lg),
                  SessionProgressRail(
                    session: session,
                    currentIndex: _controller.activityIndex,
                    completedKeys: _completedKeys,
                    onStepTapped: _controller.goToActivity,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ObjectivesCard(session: session),
                  const SizedBox(height: AppSpacing.lg),
                  ActivityHost(activity: activity, controller: _controller),
                  if (activity.guidingQuestions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _GuidingQuestionsCard(activity: activity),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  _NavigationRow(controller: _controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Set<String> get _completedKeys => {
    for (var i = 0; i < widget.session.activities.length; i++)
      if (_controller.isActivityComplete(SessionRailKeys.keyFor(i)))
        SessionRailKeys.keyFor(i),
  };
}

class _SessionTitle extends StatelessWidget {
  final TpiSession session;
  const _SessionTitle({required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: Text(
              'SESSION ${session.number}  \u2022  ${session.sourcePages}',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                color: AppColors.darkBlue,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            session.title,
            style: AppTypography.display.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.textNavy,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            session.subtitle,
            style: AppTypography.bodySecondary.copyWith(
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ObjectivesCard extends StatefulWidget {
  final TpiSession session;
  const _ObjectivesCard({required this.session});

  @override
  State<_ObjectivesCard> createState() => _ObjectivesCardState();
}

class _ObjectivesCardState extends State<_ObjectivesCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: _isExpanded
                ? 'Learning Objectives, tap to collapse'
                : 'Learning Objectives, tap to expand',
            child: InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flag_rounded,
                        color: AppColors.darkBlue,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Learning Objectives',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardTitle.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (!_isExpanded)
                              Text(
                                'Tap to view ${widget.session.objectives.length} session goals',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.darkBlue,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < widget.session.objectives.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${String.fromCharCode(97 + i)}. ',
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.session.objectives[i],
                        style: AppTypography.body.copyWith(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _GuidingQuestionsCard extends StatefulWidget {
  final SessionActivity activity;
  const _GuidingQuestionsCard({required this.activity});

  @override
  State<_GuidingQuestionsCard> createState() => _GuidingQuestionsCardState();
}

class _GuidingQuestionsCardState extends State<_GuidingQuestionsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.amberBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: _isExpanded
                ? 'Session Check and Guiding Questions, tap to collapse'
                : 'Session Check and Guiding Questions, tap to expand',
            child: InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_rounded,
                        color: AppColors.amberIcon,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Session Check & Guiding Questions',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardTitle.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (!_isExpanded)
                              Text(
                                'Tap to reflect on ${widget.activity.guidingQuestions.length} key questions',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.amberIcon,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.amberIcon,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < widget.activity.guidingQuestions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.accentYellow.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.amberBorder.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          color: AppColors.amberDeep,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        widget.activity.guidingQuestions[i],
                        style: AppTypography.body.copyWith(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _NavigationRow extends StatelessWidget {
  final SessionController controller;
  const _NavigationRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isLast = controller.isLastActivity;
    // The final step can only be left once every activity is done, which is
    // what makes "Finish Session" meaningful rather than a dead button.
    final canFinish = controller.isSessionComplete;
    final String label;
    final VoidCallback? onPressed;

    if (!isLast) {
      label = 'Next';
      onPressed = controller.next;
    } else if (canFinish) {
      label = 'Finish Session';
      onPressed = () => Navigator.of(context).maybePop();
    } else {
      label = 'Session Complete';
      onPressed = null;
    }

    final showGuidanceBanner = isLast && !canFinish;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showGuidanceBanner) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.amberSurface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.accentYellow, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.amberIcon,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Complete the current activity above to unlock Session Finish.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.amberDeep,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          children: [
            if (!controller.isFirstActivity)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.previous,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppColors.surfaceWhite.withValues(alpha: 0.95),
                    foregroundColor: AppColors.darkBlue,
                    side: const BorderSide(color: AppColors.primaryBlue, width: 2),
                    elevation: 2,
                    shadowColor: Colors.black.withValues(alpha: 0.1),
                    textStyle: AppTypography.buttonText.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
              ),
            if (!controller.isFirstActivity) const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Tooltip(
                message: isLast
                    ? (canFinish
                        ? 'Finish session and save progress'
                        : 'Complete all activities to finish')
                    : 'Proceed to next activity',
                child: ElevatedButton.icon(
                  onPressed: onPressed,
                  icon: Icon(
                    isLast ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                  label: Text(label),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppColors.darkBlue,
                    foregroundColor: AppColors.textInverse,
                    disabledBackgroundColor: AppColors.surfaceWhite.withValues(
                      alpha: 0.7,
                    ),
                    disabledForegroundColor: AppColors.textSecondary,
                    elevation: 3,
                    textStyle: AppTypography.buttonText.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textInverse,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
