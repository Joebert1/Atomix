import 'package:flutter/material.dart';

import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../widgets/element_chip.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';

/// Session 1 EXPLORE — browse single-letter and two-letter symbols by category.
class SymbolBrowseView extends StatefulWidget {
  final SymbolBrowsePayload payload;
  final SessionController controller;

  const SymbolBrowseView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<SymbolBrowseView> createState() => _SymbolBrowseViewState();
}

class _SymbolBrowseViewState extends State<SymbolBrowseView> {
  String? _category;
  String? _selectedSymbol;
  final Set<String> _explored = {};

  List<String> get _categories {
    final seen = <String>[];
    for (final fact in widget.payload.facts) {
      if (!seen.contains(fact.category)) seen.add(fact.category);
    }
    return seen;
  }

  List<SymbolFact> get _visible {
    final facts = widget.payload.facts;
    if (_category == null) return facts;
    return facts.where((f) => f.category == _category).toList();
  }

  SymbolFact? get _selected {
    if (_selectedSymbol == null) return null;
    for (final fact in widget.payload.facts) {
      if (fact.symbol == _selectedSymbol) return fact;
    }
    return null;
  }

  void _onElementTapped(String symbol) {
    AudioController.instance.playSfx(SfxType.elementSelect);
    setState(() {
      _selectedSymbol = symbol;
      _explored.add(symbol);
    });
  }

  void _completeExploration() {
    if (widget.controller.isActivityComplete(widget.controller.activityKey)) {
      return;
    }
    AudioController.instance.playSfx(SfxType.lessonComplete);
    widget.controller.recordResult(
      key: widget.controller.activityKey,
      score: 10,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final facts = widget.payload.facts;
    if (facts.isEmpty) {
      return const EmptyStateView(
        title: 'No elements',
        message: 'There is nothing to browse yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: const ScoreRules(pointsPerItem: 10, maxScore: 10),
      completed: (result) => ActivityCompleteView(
        title: 'Exploration complete',
        result: result,
        message: 'You explored the element set.',
        onRetry: () {
          widget.controller.clearCurrentActivity();
          setState(() {
            _selectedSymbol = null;
            _explored.clear();
          });
        },
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: _buildActive(),
    );
  }

  Widget _buildActive() {
    final facts = _visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CategoryFilter(
          categories: _categories,
          selected: _category,
          onSelected: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 400 ? 3 : 4;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 0.92,
              ),
              itemCount: facts.length,
              itemBuilder: (context, i) {
                final fact = facts[i];
                return _ElementTile(
                  fact: fact,
                  isSelected: fact.symbol == _selectedSymbol,
                  onTap: () => _onElementTapped(fact.symbol),
                );
              },
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        if (_selected case final fact?)
          _ElementDetailCard(
            fact: fact,
            onClose: () => setState(() => _selectedSymbol = null),
          )
        else
          const EmptyStateView(
            icon: Icons.touch_app_rounded,
            title: 'Tap an element',
            message:
                'Select any tile to see its atomic structure, valence and '
                'symbol origin.',
          ),
        const SizedBox(height: AppSpacing.md),
        PillButtonRow(
          actions: [
            PillAction(
              label: _explored.isNotEmpty
                  ? 'Complete Exploration (${_explored.length} explored)'
                  : 'Complete Exploration',
              icon: Icons.check_circle_rounded,
              color: AppColors.success,
              onPressed: _explored.isNotEmpty ? _completeExploration : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip('All', selected == null, () => onSelected(null)),
          for (final category in categories)
            _chip(category, selected == category, () => onSelected(category)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.darkBlue
                : AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? AppColors.darkBlue : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ElementTile extends StatelessWidget {
  final SymbolFact fact;
  final bool isSelected;
  final VoidCallback onTap;

  const _ElementTile({
    required this.fact,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${fact.name}, ${fact.symbol}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: elementColor(fact.symbol).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? elementColor(fact.symbol)
                  : elementColor(fact.symbol).withValues(alpha: 0.4),
              width: isSelected ? 2.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${fact.atomicNumber}',
                style: AppTypography.caption.copyWith(fontSize: 10),
              ),
              FittedBox(
                child: Text(
                  fact.symbol,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textNavy,
                  ),
                ),
              ),
              FittedBox(
                child: Text(
                  fact.name,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ElementDetailCard extends StatelessWidget {
  final SymbolFact fact;
  final VoidCallback onClose;

  const _ElementDetailCard({required this.fact, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AtomSphere(symbol: fact.symbol, size: 40),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fact.name, style: AppTypography.cardTitle),
                    Text(
                      '${fact.symbol} \u2022 atomic number ${fact.atomicNumber}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Close',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _tag('${fact.protons} protons', AppColors.accentRed),
              _tag('${fact.neutrons} neutrons', AppColors.textSecondary),
              _tag('${fact.electrons} electrons', AppColors.primaryBlue),
              _tag(
                '${fact.protons + fact.neutrons} mass number',
                AppColors.accentYellow,
              ),
              _tag(fact.category, AppColors.success),
              _tag(
                fact.isSingleLetter
                    ? 'single-letter symbol'
                    : 'two-letter symbol',
                AppColors.primaryBlue,
              ),
            ],
          ),
          if (fact.hasLatinOrigin) ...[
            const SizedBox(height: AppSpacing.sm),
            FeedbackBanner(
              kind: FeedbackKind.info,
              message: 'Symbol origin: ${fact.originName}',
              explanation: fact.originNote,
              animate: false,
            ),
          ],
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Text(
      label,
      style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

/// Represents the three fundamental subatomic particles manipulated in Session 1 SIMULATE.
enum SubatomicParticleType {
  proton,
  neutron,
  electron;

  String get displayName {
    switch (this) {
      case SubatomicParticleType.proton:
        return 'Proton';
      case SubatomicParticleType.neutron:
        return 'Neutron';
      case SubatomicParticleType.electron:
        return 'Electron';
    }
  }

  String get symbolLabel {
    switch (this) {
      case SubatomicParticleType.proton:
        return 'p\u207A';
      case SubatomicParticleType.neutron:
        return 'n\u00B0';
      case SubatomicParticleType.electron:
        return 'e\u207B';
    }
  }
}

/// Session 1 SIMULATE — assemble an atom and watch the symbol appear.
///
/// Adding a proton changes the element and therefore the symbol; adding
/// electrons or neutrons does not. That is the whole point of the activity, so
/// the screen says so as soon as the student tries.
class AtomBuilderView extends StatefulWidget {
  final AtomBuilderPayload payload;
  final SessionController controller;

  const AtomBuilderView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<AtomBuilderView> createState() => _AtomBuilderViewState();
}

class _AtomBuilderViewState extends State<AtomBuilderView> {
  int _protons = 0;
  int _neutrons = 0;
  int _electrons = 0;
  bool _hintShown = false;

  SymbolFact? get _current {
    for (final fact in widget.payload.facts) {
      if (fact.protons == _protons) return fact;
    }
    return null;
  }

  void _onParticleDelta(SubatomicParticleType particle, int delta) {
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      switch (particle) {
        case SubatomicParticleType.proton:
          _protons = (_protons + delta).clamp(0, 40);
          break;
        case SubatomicParticleType.neutron:
          _neutrons = (_neutrons + delta).clamp(0, 40);
          break;
        case SubatomicParticleType.electron:
          _electrons = (_electrons + delta).clamp(0, 40);
          break;
      }
      _hintShown = true;
    });
  }

  void _onParticleDropped(SubatomicParticleType particle) {
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      switch (particle) {
        case SubatomicParticleType.proton:
          _protons = (_protons + 1).clamp(0, 40);
          break;
        case SubatomicParticleType.neutron:
          _neutrons = (_neutrons + 1).clamp(0, 40);
          break;
        case SubatomicParticleType.electron:
          _electrons = (_electrons + 1).clamp(0, 40);
          break;
      }
      _hintShown = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final facts = widget.payload.facts;
    if (facts.isEmpty) {
      return const EmptyStateView(
        title: 'No elements',
        message: 'There is nothing to build yet.',
      );
    }

    final built = _current;

    return ActivityGate(
      controller: widget.controller,
      rules: const ScoreRules(pointsPerItem: 10, maxScore: 10),
      completed: (result) => ActivityCompleteView(
        title: 'Atom built',
        result: result,
        message: 'You assembled an atom and read its symbol.',
        nextHint: 'Only the proton count decides which element you have built.',
        onRetry: () {
          widget.controller.clearCurrentActivity();
          setState(() {
            _protons = 0;
            _neutrons = 0;
            _electrons = 0;
            _hintShown = false;
          });
        },
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Nucleus(
            protons: _protons,
            neutrons: _neutrons,
            electrons: _electrons,
            symbol: built?.symbol ?? '?',
            name: built?.name ?? 'Unknown element',
            onParticleDropped: _onParticleDropped,
          ),
          const SizedBox(height: AppSpacing.md),
          _ParticleBin(
            type: SubatomicParticleType.proton,
            label: 'Protons',
            color: AppColors.accentRed,
            count: _protons,
            onChanged: (delta) => _onParticleDelta(SubatomicParticleType.proton, delta),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ParticleBin(
            type: SubatomicParticleType.neutron,
            label: 'Neutrons',
            color: AppColors.textSecondary,
            count: _neutrons,
            onChanged: (delta) => _onParticleDelta(SubatomicParticleType.neutron, delta),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ParticleBin(
            type: SubatomicParticleType.electron,
            label: 'Electrons',
            color: AppColors.primaryBlue,
            count: _electrons,
            onChanged: (delta) => _onParticleDelta(SubatomicParticleType.electron, delta),
          ),
          const SizedBox(height: AppSpacing.md),
          if (built == null)
            const FeedbackBanner(
              kind: FeedbackKind.info,
              message: 'Add a proton',
              explanation:
                  'The number of protons decides which element you have. '
                  'Add one to reveal a symbol.',
            )
          else
            FeedbackBanner(
              kind: FeedbackKind.correct,
              message:
                  '${built.symbol} \u2014 ${built.name} '
                  '(atomic number ${built.atomicNumber})',
              explanation: _hintShown
                  ? 'The symbol changed because the proton count changed. '
                        'Neutrons and electrons never change the symbol.'
                  : 'An element is defined by its proton count alone.',
              actionLabel: 'Finish',
              onAction: () {
                widget.controller.recordResult(
                  key: widget.controller.activityKey,
                  score: 10,
                );
                setState(() {});
              },
            ),
        ],
      ),
    );
  }
}

class _Nucleus extends StatelessWidget {
  final int protons;
  final int neutrons;
  final int electrons;
  final String symbol;
  final String name;
  final ValueChanged<SubatomicParticleType>? onParticleDropped;

  const _Nucleus({
    required this.protons,
    required this.neutrons,
    required this.electrons,
    required this.symbol,
    required this.name,
    this.onParticleDropped,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<SubatomicParticleType>(
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) {
        onParticleDropped?.call(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final targetBorderColor = isHovering
            ? AppColors.primaryBlue
            : AppColors.primaryBlue.withValues(alpha: 0.3);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: isHovering
                ? AppColors.primaryBlue.withValues(alpha: 0.06)
                : AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: targetBorderColor,
              width: isHovering ? 2.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovering
                    ? AppColors.primaryBlue.withValues(alpha: 0.25)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: isHovering ? 14 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isHovering ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 160),
                child: Container(
                  width: 86,
                  height: 86,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: symbol == '?'
                        ? AppColors.divider.withValues(alpha: 0.4)
                        : elementColor(symbol),
                    boxShadow: [
                      BoxShadow(
                        color: (symbol == '?'
                                ? AppColors.disabled
                                : elementColor(symbol))
                            .withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    symbol,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: symbol == '?'
                          ? AppColors.textSecondary
                          : elementTextColor(symbol),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(name, style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  'p\u207A $protons   \u2022   n\u00B0 $neutrons   \u2022   e\u207B $electrons',
                  style: AppTypography.bodySecondary.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isHovering
                    ? 'Release to drop particle into nucleus'
                    : 'Drag particles into nucleus or tap + / \u2212 below',
                style: AppTypography.caption.copyWith(
                  color: isHovering
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                  fontWeight:
                      isHovering ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ParticleSphere extends StatelessWidget {
  final Color color;
  final String symbol;
  final double size;
  final bool elevated;

  const _ParticleSphere({
    required this.color,
    required this.symbol,
    required this.size,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.85),
            color,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: elevated ? 0.45 : 0.25),
            blurRadius: elevated ? 10 : 4,
            offset: Offset(0, elevated ? 4 : 2),
          ),
        ],
      ),
      child: Text(
        symbol,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ParticleBin extends StatelessWidget {
  final SubatomicParticleType type;
  final String label;
  final Color color;
  final int count;
  final ValueChanged<int> onChanged;

  const _ParticleBin({
    required this.type,
    required this.label,
    required this.color,
    required this.count,
    required this.onChanged,
  });

  Color get _textColor {
    if (color == AppColors.primaryBlue) return AppColors.darkBlue;
    if (color == AppColors.textSecondary) return AppColors.textSecondary;
    if (color == AppColors.accentRed) return AppColors.errorDark;
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _textColor;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Draggable<SubatomicParticleType>(
            data: type,
            feedback: Material(
              color: Colors.transparent,
              child: _ParticleSphere(
                color: color,
                symbol: type.symbolLabel,
                size: 38,
                elevated: true,
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.3,
              child: _ParticleSphere(
                color: color,
                symbol: type.symbolLabel,
                size: 28,
              ),
            ),
            child: Tooltip(
              message: 'Drag to nucleus to add $label',
              child: _ParticleSphere(
                color: color,
                symbol: type.symbolLabel,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Drag or tap \u2022 max 40',
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: activeColor,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: count < 40 ? () => onChanged(1) : null,
            icon: const Icon(Icons.add_circle_rounded),
            color: activeColor,
            tooltip: 'Add $label',
          ),
          IconButton(
            onPressed: count > 0 ? () => onChanged(-1) : null,
            icon: const Icon(Icons.remove_circle_rounded),
            color: activeColor,
            tooltip: 'Remove $label',
          ),
        ],
      ),
    );
  }
}
