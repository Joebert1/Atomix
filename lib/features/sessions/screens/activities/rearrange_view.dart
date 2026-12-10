import 'package:flutter/material.dart';

import '../../../../chemistry/models/formula.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../widgets/molecule_view.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/equation_banner.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';

/// Session 4 SIMULATE / Session 5 SIMULATE — break reactant bonds and rebuild
/// the products from exactly the same atoms.
///
/// The interaction is deliberately *not* coefficient balancing:
///
///  1. each reactant molecule is torn apart into individual atoms;
///  2. the freed atoms are placed, one at a time, into the product slots;
///  3. the product is only accepted when every slot holds the right symbol AND
///     no atoms are left over — which is the Law of Conservation of Mass shown
///     as a hands-on task.
class RearrangeView extends StatefulWidget {
  final RearrangePayload payload;
  final SessionController controller;

  const RearrangeView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<RearrangeView> createState() => _RearrangeViewState();
}

class _RearrangeViewState extends State<RearrangeView> {
  int _index = 0;
  int _rebuilt = 0;

  /// Symbols freed from the reactant molecules and waiting to be placed.
  late List<String> _tray;

  /// Symbols placed into the product slots, in order.
  late List<String?> _placed;

  /// Reactant molecules that have not been broken yet.
  late List<bool> _broken;

  /// Which molecule has been dropped into which equation slot.
  ///
  /// Slot `i` below `reactants.length` is "Reactant i+1"; the rest are the
  /// products, in order. This is the drag-and-drop state of PDF page 15 (V-05)
  /// and it drives exactly the same state the tap path already used — the drop
  /// never invents chemistry of its own.
  final Map<int, Formula> _dropped = {};

  RearrangeChallenge get _challenge => widget.payload.challenges[_index];

  bool get _isLast => _index == widget.payload.challenges.length - 1;

  /// The product formula expanded into one symbol per atom, with the
  /// coefficient repeated for each molecule.
  List<String> get _required {
    final result = <String>[];
    for (final product in _challenge.equation.products) {
      final counts = product.formula.atomCounts;
      for (final entry in counts.entries) {
        for (var i = 0; i < entry.value * product.coefficient; i++) {
          result.add(entry.key);
        }
      }
    }
    return result;
  }

  /// The molecules the source's tray lists: every distinct formula the whole
  /// challenge set can be built from, reactants first.
  List<Formula> get _moleculeShelf {
    final seen = <Formula>[];
    for (final challenge in widget.payload.challenges) {
      for (final substance in [
        ...challenge.equation.reactants,
        ...challenge.equation.products,
      ]) {
        if (!seen.any((f) => f.toString() == substance.formula.toString())) {
          seen.add(substance.formula);
        }
      }
    }
    return seen;
  }

  /// The molecules the drop board accepts, in slot order.
  List<Formula> get _slotExpectations => [
    for (final r in _challenge.equation.reactants) r.formula,
    for (final p in _challenge.equation.products) p.formula,
  ];

  /// The `[start, end)` block of [_placed] that product `index` owns, using the
  /// same atom ordering [_required] was built with.
  (int, int) _productBlock(int index) {
    var start = 0;
    for (var j = 0; j < index; j++) {
      final product = _challenge.equation.products[j];
      start += product.totalAtomCounts.values.fold<int>(0, (a, b) => a + b);
    }
    final end = index + 1 < _challenge.equation.products.length
        ? _productBlock(index + 1).$1
        : _required.length;
    return (start, end);
  }

  bool get _allBroken => _broken.every((isBroken) => isBroken);

  bool get _slotsFull => _placed.every((symbol) => symbol != null);

  bool get _matchesExactly {
    if (!_allBroken || !_slotsFull) return false;
    for (var i = 0; i < _placed.length; i++) {
      if (_placed[i] != _required[i]) return false;
    }
    // Nothing may be left over: that is conservation of mass.
    return _tray.isEmpty;
  }

  @override
  void initState() {
    super.initState();
    _initChallenge();
  }

  void _initChallenge() {
    _tray = <String>[];
    _placed = List<String?>.filled(_required.length, null);
    _broken = List<bool>.filled(_challenge.equation.reactants.length, false);
    _dropped.clear();
  }

  @override
  Widget build(BuildContext context) {
    final challenges = widget.payload.challenges;
    if (challenges.isEmpty) {
      return const EmptyStateView(
        title: 'No reactions',
        message: 'There is nothing to rearrange yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: ScoreRules(
        pointsPerItem: 10,
        maxScore: widget.payload.challenges.length * 10,
      ),
      completed: (result) => ActivityCompleteView(
        title: 'Rearrangement complete',
        result: result,
        message: 'Rearrangement complete.',
        messageFor: (r) =>
            'You rebuilt ${r.score.correct} of ${r.rules.itemCount} reactions '
            'using the same atoms.',
        nextHint: 'No atoms were created or destroyed along the way.',
        onRetry: _reset,
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: _buildActive(),
    );
  }

  Widget _buildActive() {
    final challenge = _challenge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.25),
            ),
          ),
          child: Text(
            challenge.title,
            textAlign: TextAlign.center,
            style: AppTypography.cardTitle.copyWith(
              color: AppColors.darkBlue,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ProgressCounterPill(
                label:
                    'Reaction ${_index + 1} of ${widget.payload.challenges.length}',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label: '$_rebuilt rebuilt',
              isPositive: true,
              showIcon: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AtomCountComparison(
          equation: challenge.equation,
          title: 'Atoms before and after',
        ),
        if (widget.payload.showMoleculeTray) ...[
          const SizedBox(height: AppSpacing.md),
          _MoleculeDragBoard(
            challenge: challenge,
            shelf: _moleculeShelf,
            dropped: _dropped,
            onDrop: _acceptMolecule,
            onTapCard: _dropIntoFirstFit,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        _ReactantTray(
          formulas: challenge.reactantFormulas,
          broken: _broken,
          onBreak: (i) => _breakBonds(i),
        ),
        const SizedBox(height: AppSpacing.sm),
        _Tray(
          atoms: _tray,
          emptyLabel: _allBroken
              ? 'All bonds broken. Tap an atom to place it.'
              : 'Break every reactant bond to free the atoms.',
          onPlace: _place,
        ),
        const SizedBox(height: AppSpacing.md),
        _ProductSlots(
          formulas: challenge.productFormulas,
          required: _required,
          placed: _placed,
          onUndo: _undoLast,
        ),
        const SizedBox(height: AppSpacing.sm),
        PillButtonRow(
          actions: [
            PillAction(
              label: 'Hint',
              icon: Icons.lightbulb_rounded,
              color: AppColors.accentYellow,
              onPressed: challenge.hint.isEmpty
                  ? null
                  : () => _showHint(challenge),
            ),
            PillAction(
              label: 'Reset',
              icon: Icons.refresh_rounded,
              color: AppColors.textSecondary,
              onPressed: _resetChallenge,
            ),
            PillAction(
              label: _isLast ? 'Finish' : 'Next Reaction',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.success,
              onPressed: _matchesExactly ? _advance : null,
            ),
          ],
        ),
        if (_hintText != null) ...[
          const SizedBox(height: AppSpacing.sm),
          FeedbackBanner(
            kind: FeedbackKind.info,
            message: 'Hint',
            explanation: _hintText!,
          ),
        ],
      ],
    );
  }

  String? _hintText;

  void _showHint(RearrangeChallenge challenge) {
    setState(() => _hintText = challenge.hint);
  }

  void _breakBonds(int moleculeIndex) {
    setState(() {
      _breakBondsInternal(moleculeIndex);
      // Keep the \? + ? → ?\ strip honest whichever path broke the bond.
      _dropped.putIfAbsent(
        moleculeIndex,
        () => _challenge.equation.reactants[moleculeIndex].formula,
      );
    });
  }

  /// The state change behind both the reactant chip tap and a reactant drop.
  void _breakBondsInternal(int moleculeIndex) {
    if (_broken[moleculeIndex]) return;
    _broken[moleculeIndex] = true;
    final substance = _challenge.equation.reactants[moleculeIndex];
    substance.formula.atomCounts.forEach((symbol, count) {
      for (var n = 0; n < count * substance.coefficient; n++) {
        _tray.add(symbol);
      }
    });
    _hintText = null;
  }

  void _place(String symbol) {
    setState(() {
      final target = _placed.indexWhere((slot) => slot == null);
      if (target < 0) return;
      _placed[target] = symbol;
      _tray.remove(symbol);
    });
  }

  /// Accepts a molecule dropped on (or tapped into) equation slot [slot].
  ///
  /// A slot only ever accepts the molecule that belongs in it, so the board can
  /// never install chemistry the challenge does not contain. A reactant drop is
  /// exactly the same transition as tapping that reactant in the tray below;
  /// a product drop fills that product's block of the existing atom slots.
  void _acceptMolecule(int slot, Formula formula) {
    final expected = _slotExpectations;
    if (slot < 0 || slot >= expected.length) return;
    if (formula.toString() != expected[slot].toString()) return;

    setState(() {
      if (_dropped.containsKey(slot)) return;
      _dropped[slot] = formula;
      final reactants = _challenge.equation.reactants.length;
      if (slot < reactants) {
        _breakBondsInternal(slot);
        return;
      }
      final (start, end) = _productBlock(slot - reactants);
      for (var i = start; i < end; i++) {
        if (_placed[i] != null) return;
      }
      for (var i = start; i < end; i++) {
        _placed[i] = _required[i];
        _tray.remove(_required[i]);
      }
    });
  }

  /// The keyboard/screen-reader alternative to dragging: put a molecule into
  /// the first slot that is still waiting for it.
  void _dropIntoFirstFit(Formula formula) {
    final expected = _slotExpectations;
    for (var slot = 0; slot < expected.length; slot++) {
      if (_dropped.containsKey(slot)) continue;
      if (expected[slot].toString() == formula.toString()) {
        _acceptMolecule(slot, formula);
        return;
      }
    }
  }

  void _undoLast() {
    setState(() {
      for (var i = _placed.length - 1; i >= 0; i--) {
        if (_placed[i] != null) {
          _tray.add(_placed[i]!);
          _placed[i] = null;
          return;
        }
      }
    });
  }

  void _advance() {
    if (_isLast) {
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _rebuilt * 10,
      );
      setState(() {});
      return;
    }
    setState(() {
      _rebuilt += 1;
      _index += 1;
      _initChallenge();
      _hintText = null;
    });
  }

  void _resetChallenge() {
    setState(() {
      _initChallenge();
      _hintText = null;
    });
  }

  void _reset() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _rebuilt = 0;
      _index = 0;
      _initChallenge();
      _hintText = null;
    });
  }
}

/// PDF page 15 (V-05, Session 5 SIMULATE) "Drag and Drop".
///
/// The source states the interaction in its own subtitle — *"Drag the
/// molecules to complete the chemical equation."* — and draws a six-dot grip
/// handle on every tray card, a dashed "Drop here" box per slot and an
/// `? + ? → ?` equation strip. This board reproduces that.
///
/// It is an **addition** to, not a replacement for, the tap flow below: the
/// reactant chips, the free-atom tray and the product slots all still work, so
/// the activity stays usable by touch, by screen reader and by anyone who
/// cannot drag.
class _MoleculeDragBoard extends StatelessWidget {
  final RearrangeChallenge challenge;
  final List<Formula> shelf;
  final Map<int, Formula> dropped;
  final void Function(int slot, Formula formula) onDrop;
  final void Function(Formula formula) onTapCard;

  const _MoleculeDragBoard({
    required this.challenge,
    required this.shelf,
    required this.dropped,
    required this.onDrop,
    required this.onTapCard,
  });

  /// Slots are the reactants first, then the products — the order the source
  /// prints them in "Reactant 1 / Reactant 2 / Product".
  List<_SlotSpec> get _slots {
    final reactants = challenge.equation.reactants.length;
    final specs = <_SlotSpec>[];
    for (var i = 0; i < reactants; i++) {
      specs.add(
        _SlotSpec(
          index: i,
          title: 'Reactant ${i + 1}',
          substance: challenge.equation.reactants[i],
          expected: challenge.equation.reactants[i].formula,
        ),
      );
    }
    for (var i = 0; i < challenge.equation.products.length; i++) {
      specs.add(
        _SlotSpec(
          index: reactants + i,
          isProduct: true,
          title: 'Product',
          substance: challenge.equation.products[i],
          expected: challenge.equation.products[i].formula,
        ),
      );
    }
    return specs;
  }

  @override
  Widget build(BuildContext context) {
    final slots = _slots;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app_rounded,
                size: 14,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Drag the molecules to complete the chemical equation.',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _EquationStrip(slots: slots, dropped: dropped),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Available Molecules',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final formula in shelf)
                _MoleculeCard(
                  substance: Substance(formula: formula),
                  onTap: () => onTapCard(formula),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // V-05 prints the three slots as columns, side by side.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < slots.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _DropSlot(
                    spec: slots[i],
                    filled: dropped[slots[i].index] != null,
                    onAccept: (formula) => onDrop(slots[i].index, formula),
                  ),
                ),
              ],
            ],
          ),
          Text(
            'You can also tap a card, then use the reactant list and the atom '
            'slots below.',
            style: AppTypography.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SlotSpec {
  final int index;
  final String title;
  final Substance substance;
  final Formula expected;
  final bool isProduct;

  const _SlotSpec({
    required this.index,
    required this.title,
    required this.substance,
    required this.expected,
    this.isProduct = false,
  });
}

/// The source's `? + ? → ?` strip: one token per slot, replaced by the formula
/// once the right molecule has been dropped in.
class _EquationStrip extends StatelessWidget {
  final List<_SlotSpec> slots;
  final Map<int, Formula> dropped;

  const _EquationStrip({required this.slots, required this.dropped});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final slot in slots) ...[
              if (slot.index > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    slot.isProduct ? '\u2192' : '+',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
              Container(
                width: 62,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dropped[slot.index] != null
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: dropped[slot.index] != null
                        ? AppColors.success
                        : AppColors.divider,
                  ),
                ),
                child: FittedBox(
                  child: Text(
                    dropped[slot.index] != null
                        ? prettyFormula(slot.substance.toString())
                        : '?',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One "Drop here" box with the source's "Atom Count" strip underneath.
class _DropSlot extends StatelessWidget {
  final _SlotSpec spec;
  final bool filled;
  final void Function(Formula formula) onAccept;

  const _DropSlot({
    required this.spec,
    required this.filled,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    final counts = spec.substance.totalAtomCounts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          spec.title,
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        DragTarget<Formula>(
          onWillAcceptWithDetails: (details) =>
              details.data.toString() == spec.expected.toString(),
          onAcceptWithDetails: (details) => onAccept(details.data),
          builder: (context, candidates, rejected) => _SlotBox(
            filled: filled,
            highlighted: candidates.isNotEmpty,
            substance: spec.substance,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
          ),
          // V-05 prints 'Atom Count' as a small header above the chips.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Atom Count',
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Wrap(
                spacing: 6,
                runSpacing: 2,
                children: [
                  for (final entry in counts.entries)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AtomSphere(symbol: entry.key, size: 16),
                        const SizedBox(width: 3),
                        Text(
                          filled ? '${entry.value}' : '\u2013',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The dashed "Drop here" box: dashed while empty and waiting, filled with the
/// molecule once the drop lands.
class _SlotBox extends StatelessWidget {
  final bool filled;
  final bool highlighted;
  final Substance substance;

  const _SlotBox({
    required this.filled,
    required this.highlighted,
    required this.substance,
  });

  @override
  Widget build(BuildContext context) {
    final active = highlighted || filled;
    return Container(
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: active
              ? AppColors.success
              : AppColors.primaryBlue.withValues(alpha: 0.55),
          radius: 12,
        ),
        child: filled
            // Scale-down is the safety net for a wide substance such as
            // `2H2O`, whose copies stand side by side like the tray cards.
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MoleculeView(
                      substance: substance,
                      atomSize: 18,
                      copyAxis: Axis.horizontal,
                    ),
                    Text(
                      prettyFormula(substance.toString()),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.touch_app_rounded,
                    size: 18,
                    color: AppColors.disabled,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Drop here',
                    style: AppTypography.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
      ),
    );
  }
}

/// A dashed rounded rectangle, so an empty slot reads as a target exactly the
/// way the source draws it.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(radius)),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 5).clamp(0, metric.length)),
          paint,
        );
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// One molecule card: the ball-and-stick cluster, the formula and the six-dot
/// grip the source draws on every tray card.
///
/// Draggable for pointer users; tapping the card performs the same drop into
/// the first slot still waiting for that molecule, which is the accessible
/// alternative.
class _MoleculeCard extends StatelessWidget {
  final Substance substance;
  final VoidCallback onTap;

  const _MoleculeCard({required this.substance, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    return Semantics(
      button: true,
      label: 'Add ${prettyFormula(substance.toString())} to the equation',
      child: Draggable<Formula>(
        data: substance.formula,
        feedback: Material(
          color: Colors.transparent,
          child: Opacity(opacity: 0.9, child: card),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: card),
        child: card,
      ),
    );
  }

  Widget _card(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 86,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primaryBlue.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoleculeView(substance: substance, atomSize: 20),
                  ),
                ),
                const Icon(
                  Icons.drag_indicator_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              prettyFormula(substance.toString()),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.darkBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactantTray extends StatelessWidget {
  final List<String> formulas;
  final List<bool> broken;
  final ValueChanged<int> onBreak;

  const _ReactantTray({
    required this.formulas,
    required this.broken,
    required this.onBreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reactants — tap to break the bonds',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: 6,
            children: [
              for (var i = 0; i < formulas.length; i++)
                Semantics(
                  button: !broken[i],
                  label: 'Break bonds in ${formulas[i]}',
                  child: InkWell(
                    onTap: broken[i] ? null : () => onBreak(i),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: broken[i]
                            ? AppColors.disabled.withValues(alpha: 0.15)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: broken[i]
                              ? AppColors.disabled
                              : AppColors.primaryBlue,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            broken[i]
                                ? Icons.check_circle_rounded
                                : Icons.link_rounded,
                            size: 14,
                            color: broken[i]
                                ? AppColors.success
                                : AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formulas[i],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: broken[i]
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tray extends StatelessWidget {
  final List<String> atoms;
  final String emptyLabel;
  final ValueChanged<String> onPlace;

  const _Tray({
    required this.atoms,
    required this.emptyLabel,
    required this.onPlace,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Free atoms (${atoms.length})',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          if (atoms.isEmpty)
            Text(emptyLabel, style: AppTypography.caption)
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final symbol in atoms)
                  _AtomButton(symbol: symbol, onTap: () => onPlace(symbol)),
              ],
            ),
        ],
      ),
    );
  }
}

class _AtomButton extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;

  const _AtomButton({required this.symbol, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Place $symbol atom',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AtomSphere(symbol: symbol, size: 30),
      ),
    );
  }
}

class _ProductSlots extends StatelessWidget {
  final List<String> formulas;
  final List<String> required;
  final List<String?> placed;
  final VoidCallback onUndo;

  const _ProductSlots({
    required this.formulas,
    required this.required,
    required this.placed,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Products — ${formulas.join(' + ')}',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(onPressed: onUndo, child: const Text('Undo')),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < placed.length; i++)
                _Slot(symbol: placed[i], requiredSymbol: required[i]),
            ],
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  final String? symbol;
  final String requiredSymbol;

  const _Slot({required this.symbol, required this.requiredSymbol});

  @override
  Widget build(BuildContext context) {
    if (symbol == null) {
      return Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.disabled, width: 1.5),
        ),
        child: const Icon(
          Icons.add_rounded,
          size: 16,
          color: AppColors.disabled,
        ),
      );
    }
    final right = symbol == requiredSymbol;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AtomSphere(symbol: symbol!, size: 34),
        if (!right)
          const Positioned(
            right: -2,
            top: -2,
            child: Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.accentRed,
            ),
          ),
      ],
    );
  }
}

/// Session 4 EXPLORE — the reaction bench.
///
/// The student picks a reactant set, triggers the transformation and sees the
/// atom balance confirmed. This is an observation activity, not a balance-it
/// activity, so there is nothing to guess wrong.
class ReactionBenchView extends StatefulWidget {
  final ReactionBenchPayload payload;
  final SessionController controller;

  const ReactionBenchView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<ReactionBenchView> createState() => _ReactionBenchViewState();
}

class _ReactionBenchViewState extends State<ReactionBenchView> {
  int _index = 0;
  int _observed = 0;
  bool _triggered = false;
  bool _shown = false;

  RearrangeChallenge get _challenge => widget.payload.challenges[_index];

  bool get _isLast => _index == widget.payload.challenges.length - 1;

  @override
  Widget build(BuildContext context) {
    final challenges = widget.payload.challenges;
    if (challenges.isEmpty) {
      return const EmptyStateView(
        title: 'No reactions',
        message: 'There is nothing on the bench yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: ScoreRules(pointsPerItem: 10, maxScore: challenges.length * 10),
      completed: (result) => ActivityCompleteView(
        title: 'Bench explored',
        result: result,
        message: 'Bench explored.',
        messageFor: (r) =>
            'You observed ${r.score.correct} of ${r.rules.itemCount} '
            'reactions. Every one conserved its atoms.',
        onRetry: () {
          widget.controller.clearCurrentActivity();
          setState(() {
            _index = 0;
            _observed = 0;
            _triggered = false;
            _shown = false;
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
    final challenge = _challenge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ProgressCounterPill(
                label:
                    'Reaction ${_index + 1} of ${widget.payload.challenges.length}',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label: '$_observed observed',
              isPositive: true,
              showIcon: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            challenge.title,
            textAlign: TextAlign.center,
            style: AppTypography.cardTitle,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _BenchStage(
          reactants: challenge.reactantFormulas,
          products: challenge.productFormulas,
          triggered: _triggered,
        ),
        const SizedBox(height: AppSpacing.md),
        PillButtonRow(
          actions: [
            PillAction(
              label: _triggered ? 'Reset Bench' : 'Trigger Reaction',
              icon: _triggered
                  ? Icons.refresh_rounded
                  : Icons.local_fire_department_rounded,
              color: _triggered ? AppColors.textSecondary : AppColors.accentRed,
              onPressed: _trigger,
            ),
            PillAction(
              label: _isLast ? 'Finish' : 'Next Reaction',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.success,
              onPressed: _triggered ? _advance : null,
            ),
          ],
        ),
        if (_shown) ...[
          const SizedBox(height: AppSpacing.md),
          FeedbackBanner(
            kind: FeedbackKind.correct,
            message: 'Mass is conserved',
            explanation:
                '${challenge.totalReactantAtoms} atoms went in and '
                '${challenge.totalProductAtoms} atoms came out. The balance '
                'scale verifies that every reactant atom is accounted for.',
          ),
          const SizedBox(height: AppSpacing.md),
          AtomCountComparison(
            equation: challenge.equation,
            title: 'Atom Count',
          ),
        ],
      ],
    );
  }

  void _trigger() {
    setState(() {
      if (_triggered) {
        _triggered = false;
        _shown = false;
        return;
      }
      _triggered = true;
      _shown = true;
      _observed += 1;
    });
  }

  void _advance() {
    if (_isLast) {
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _observed * 10,
      );
      setState(() {});
      return;
    }
    setState(() {
      _index += 1;
      _triggered = false;
      _shown = false;
    });
  }
}

class _BenchStage extends StatelessWidget {
  final List<String> reactants;
  final List<String> products;
  final bool triggered;

  const _BenchStage({
    required this.reactants,
    required this.products,
    required this.triggered,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryBlue.withValues(alpha: 0.1),
            AppColors.success.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Side(heading: 'Reactants', formulas: reactants),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  triggered
                      ? Icons.check_circle_rounded
                      : Icons.arrow_forward_rounded,
                  key: ValueKey(triggered),
                  size: 28,
                  color: triggered ? AppColors.success : AppColors.darkBlue,
                ),
              ),
              Expanded(
                child: _Side(
                  heading: 'Products',
                  formulas: products,
                  dimmed: !triggered,
                ),
              ),
            ],
          ),
          if (!triggered) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Press Trigger Reaction to break the bonds and form the '
              'products.',
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  final String heading;
  final List<String> formulas;
  final bool dimmed;

  const _Side({
    required this.heading,
    required this.formulas,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          heading,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w900,
            color: dimmed ? AppColors.disabled : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        for (final formula in formulas)
          FittedBox(
            child: Text(
              prettyFormula(formula),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: dimmed ? AppColors.disabled : AppColors.darkBlue,
              ),
            ),
          ),
      ],
    );
  }
}
