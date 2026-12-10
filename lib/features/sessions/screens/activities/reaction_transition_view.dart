import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../chemistry/validation/validator.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../widgets/molecule_view.dart';
import '../../models/session_content.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/equation_banner.dart';

/// Session 4 LEARN (PDF page 10) — the three-pane reaction player.
///
/// The page specifies the screen in words only: *"High-definition reaction
/// video/animation player divided into 'Reactants (Before)', 'Transition State
/// (Bond Breaking)' and 'Products (After)' with full chemical equation display
/// and mass balance counter"*, driven by *"play, pause, rewind, scrub bar,
/// slow-motion control, and toggleable annotation overlays"*, and explains that
/// *"reactant molecules collide, energy is absorbed, original bonds break, and
/// free atoms rearrange into new product molecules"*.
///
/// There is no screenshot for this screen, so nothing beyond that text is
/// modelled: three labelled panes, the equation, a mass balance counter and the
/// transport. The middle pane shows the reactant atoms with no bonds at all —
/// that is what "Bond Breaking" means — and the product pane shows the same
/// atoms joined into the new substances.
class ReactionTransitionView extends StatefulWidget {
  final ReactionTransitionBlock block;

  const ReactionTransitionView({super.key, required this.block});

  @override
  State<ReactionTransitionView> createState() => _ReactionTransitionViewState();
}

class _ReactionTransitionViewState extends State<ReactionTransitionView>
    with SingleTickerProviderStateMixin {
  /// Normal playback length for one full before → break → after pass.
  static const Duration _normal = Duration(milliseconds: 2400);
  static const Duration _slow = Duration(milliseconds: 7200);

  late final AnimationController _controller;
  bool _annotations = true;

  Equation get _equation => widget.block.equation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _normal);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _slowMotion => _controller.duration == _slow;

  void _togglePlayback() {
    setState(() {
      if (_controller.isAnimating) {
        _controller.stop();
      } else {
        if (_controller.value >= 1) _controller.reset();
        _controller.forward();
      }
    });
  }

  void _rewind() {
    setState(_controller.reset);
  }

  void _toggleSpeed() {
    final nowPlaying = _controller.isAnimating;
    _controller.stop();
    setState(() {
      _controller.duration = _slowMotion ? _normal : _slow;
      if (nowPlaying) _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final left = EquationValidator.countSide(_equation.reactants);
    final right = EquationValidator.countSide(_equation.products);
    final leftTotal = left.values.fold<int>(0, (a, b) => a + b);
    final rightTotal = right.values.fold<int>(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EquationBanner(
            equation: _equation,
            coefficients: [
              for (final s in _equation.reactants) s.coefficient,
              for (final s in _equation.products) s.coefficient,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              // Three panes side by side when there is room, stacked when the
              // phone is narrow, so 360-wide devices never overflow.
              final stacked = constraints.maxWidth < 420;
              final panes = <Widget>[
                _Pane(
                  title: 'Reactants (Before)',
                  color: AppColors.primaryBlue,
                  child: _MoleculeStrip(substances: _equation.reactants),
                ),
                _Pane(
                  title: 'Transition State (Bond Breaking)',
                  color: AppColors.accentRed,
                  child: _MoleculeStrip(
                    substances: _equation.reactants,
                    dissociated: true,
                  ),
                ),
                _Pane(
                  title: 'Products (After)',
                  color: AppColors.success,
                  child: _MoleculeStrip(substances: _equation.products),
                ),
              ];

              if (stacked) {
                return Column(
                  children: [
                    for (var i = 0; i < panes.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      panes[i],
                    ],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < panes.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(child: panes[i]),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _MassBalanceCounter(before: leftTotal, after: rightTotal),
          const SizedBox(height: AppSpacing.sm),
          _Transport(
            controller: _controller,
            slowMotion: _slowMotion,
            annotations: _annotations,
            onPlayPause: _togglePlayback,
            onRewind: _rewind,
            onToggleSpeed: _toggleSpeed,
            onToggleAnnotations: () =>
                setState(() => _annotations = !_annotations),
          ),
          if (_annotations && widget.block.notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final note in widget.block.notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  note,
                  style: AppTypography.caption.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Pane extends StatelessWidget {
  final String title;
  final Color color;
  final Widget child;

  const _Pane({required this.title, required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _MoleculeStrip extends StatelessWidget {
  final List<Substance> substances;
  final bool dissociated;

  const _MoleculeStrip({required this.substances, this.dissociated = false});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: 6,
      children: [
        for (final substance in substances)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoleculeView(
                substance: substance,
                atomSize: 18,
                dissociated: dissociated,
              ),
              Text(
                prettyFormula(substance.toString()),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: AppColors.darkBlue,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// The page's "mass balance counter": the same atom total on both sides.
class _MassBalanceCounter extends StatelessWidget {
  final int before;
  final int after;

  const _MassBalanceCounter({required this.before, required this.after});

  @override
  Widget build(BuildContext context) {
    final equal = before == after;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.darkBlue.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            equal ? Icons.check_circle_rounded : Icons.info_rounded,
            size: 16,
            color: equal ? AppColors.success : AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Mass balance: $before atoms before \u2192 $after atoms after',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "play, pause, rewind, scrub bar, slow-motion control" (PDF page 10).
class _Transport extends StatelessWidget {
  final AnimationController controller;
  final bool slowMotion;
  final bool annotations;
  final VoidCallback onPlayPause;
  final VoidCallback onRewind;
  final VoidCallback onToggleSpeed;
  final VoidCallback onToggleAnnotations;

  const _Transport({
    required this.controller,
    required this.slowMotion,
    required this.annotations,
    required this.onPlayPause,
    required this.onRewind,
    required this.onToggleSpeed,
    required this.onToggleAnnotations,
  });

  @override
  Widget build(BuildContext context) {
    final playing = controller.isAnimating;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: onRewind,
              icon: const Icon(Icons.replay_rounded),
              color: AppColors.textSecondary,
              tooltip: 'Rewind',
            ),
            IconButton(
              onPressed: onPlayPause,
              iconSize: 36,
              icon: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
              color: AppColors.primaryBlue,
              tooltip: playing ? 'Pause' : 'Play',
            ),
            IconButton(
              onPressed: onToggleSpeed,
              icon: Icon(
                slowMotion
                    ? Icons.slow_motion_video_rounded
                    : Icons.fast_forward_rounded,
              ),
              color: slowMotion
                  ? AppColors.accentYellow
                  : AppColors.textSecondary,
              tooltip: slowMotion ? 'Normal speed' : 'Slow motion',
            ),
            IconButton(
              onPressed: onToggleAnnotations,
              icon: Icon(
                annotations
                    ? Icons.subtitles_rounded
                    : Icons.subtitles_off_rounded,
              ),
              color: annotations
                  ? AppColors.primaryBlue
                  : AppColors.textSecondary,
              tooltip: annotations ? 'Hide annotations' : 'Show annotations',
            ),
          ],
        ),
        AnimatedBuilder(
          animation: controller,
          builder: (context, _) => Slider(
            value: controller.value,
            onChanged: (value) {
              controller.value = value;
            },
          ),
        ),
      ],
    );
  }
}
