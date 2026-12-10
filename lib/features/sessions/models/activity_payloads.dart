import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../widgets/difficulty_selector.dart';
import 'session_content.dart';

/// Marker for the typed content of an activity. Each concrete payload maps to
/// one interactive renderer in the session UI.
sealed class ActivityPayload {
  const ActivityPayload();
}

// --- LEARN -----------------------------------------------------------------

/// Prose / worked-example lesson content.
class LessonPayload extends ActivityPayload {
  final List<LessonBlock> blocks;
  const LessonPayload(this.blocks);
}

/// A tap-to-reveal learning card (Session 8 and 9 LEARN).
class RevealCard {
  final String title;
  final String definition;
  final String exampleFormula;
  final String exampleCaption;

  const RevealCard({
    required this.title,
    required this.definition,
    this.exampleFormula = '',
    this.exampleCaption = '',
  });
}

class RevealCardsPayload extends ActivityPayload {
  final List<RevealCard> cards;

  /// When true, an atom-count comparison button is offered alongside the cards
  /// (Session 8: "A Show Atom Count button displays the number of atoms on
  /// each side of an equation").
  final Equation? showAtomCountEquation;

  /// The scored Knowledge Check the source places at the end of LEARN
  /// (Session 8, p. 42): five items, 5 points each, maximum 25.
  final QuizPayload? knowledgeCheck;

  const RevealCardsPayload(
    this.cards, {
    this.showAtomCountEquation,
    this.knowledgeCheck,
  });
}

/// A step-by-step guided walk-through (Session 9 "Step-by-Step Balancing Guide").
class GuidedStep {
  final String instruction;
  final List<int> coefficients;
  final String note;

  const GuidedStep(this.instruction, this.coefficients, this.note);
}

class GuidedBalancePayload extends ActivityPayload {
  final Equation equation;
  final List<GuidedStep> steps;
  final String verification;

  /// The scored Knowledge Check the source places at the end of LEARN
  /// (Session 9, pp. 48-49): five items, 5 points each, maximum 25.
  final QuizPayload? knowledgeCheck;

  const GuidedBalancePayload({
    required this.equation,
    required this.steps,
    required this.verification,
    this.knowledgeCheck,
  });
}

// --- EXPLORE ---------------------------------------------------------------

/// Session 1: browse single-letter vs two-letter symbols by category.
class SymbolBrowsePayload extends ActivityPayload {
  final List<SymbolFact> facts;
  const SymbolBrowsePayload(this.facts);
}

/// Classify equations, or pick out the reactant/product role of a substance.
class ClassifyPayload extends ActivityPayload {
  final ClassificationMode mode;
  final List<BalanceClassItem> balanceItems;
  final List<RoleClassItem> roleItems;
  final ScoreRules? rules;

  /// Session 7 EXPLORE only (PDF page 35, V-34): the source's screen replaces
  /// the plain atom-count table with the "Interactive Atom Counter" — a
  /// ball-and-stick cluster per substance and a `− value +` stepper per
  /// element, so the steppers change only what is *displayed* while the
  /// BALANCED / NOT BALANCED verdict stays engine-derived.
  final bool interactiveAtomCounter;

  const ClassifyPayload.balanced({
    required this.balanceItems,
    this.rules,
    this.interactiveAtomCounter = false,
  }) : mode = ClassificationMode.balanced,
       roleItems = const [];

  const ClassifyPayload.role({required this.roleItems, this.rules})
    : mode = ClassificationMode.role,
      balanceItems = const [],
      interactiveAtomCounter = false;

  int get itemCount => mode == ClassificationMode.balanced
      ? balanceItems.length
      : roleItems.length;
}

/// Interactive atom counter: "how many X atoms are in Y?".
class AtomCounterPayload extends ActivityPayload {
  final List<AtomCountQuestion> questions;
  final String subtitle;
  const AtomCounterPayload(this.questions, {this.subtitle = ''});
}

/// Session 4: pick a reactant set and watch it transform.
class ReactionBenchPayload extends ActivityPayload {
  final List<RearrangeChallenge> challenges;
  const ReactionBenchPayload(this.challenges);
}

// --- SIMULATE --------------------------------------------------------------

/// Coefficient-only balancing. Subscripts are never editable.
class BalanceSimPayload extends ActivityPayload {
  final List<BalanceChallenge> challenges;
  final ScoreRules? rules;
  final bool showProgressCounter;

  const BalanceSimPayload(
    this.challenges, {
    this.rules,
    this.showProgressCounter = true,
  });
}

/// Session 3 formula construction. The ONLY activity where a student adjusts a
/// subscript, and it is explicitly not an equation-balancing task.
class FormulaBuildPayload extends ActivityPayload {
  final List<FormulaBuildChallenge> challenges;
  final String banner;
  const FormulaBuildPayload(this.challenges, {this.banner = ''});
}

/// Session 4: break bonds and rebuild products from the same atoms.
class RearrangePayload extends ActivityPayload {
  final List<RearrangeChallenge> challenges;

  /// Session 5 SIMULATE only (PDF page 15, V-05): the source's screen opens
  /// with an **"Available Molecules"** tray of draggable H₂ / O₂ / H₂O cards,
  /// each drawn as a ball-and-stick cluster with a grip handle, beside three
  /// reactant/product drop zones that each carry an "Atom Count" panel.
  /// Session 4 SIMULATE (page 11) instead specifies atomic spheres on a
  /// drag-and-drop bench, so the tray stays off by default.
  final bool showMoleculeTray;

  const RearrangePayload(this.challenges, {this.showMoleculeTray = false});
}

/// Session 1: assemble an atom and watch the symbol appear.
class AtomBuilderPayload extends ActivityPayload {
  final List<SymbolFact> facts;
  const AtomBuilderPayload(this.facts);
}

// --- PLAY ------------------------------------------------------------------

/// How a quiz is presented. Session 10 uses three different presentations for
/// the same quiz mechanic, exactly as the source describes them.
enum QuizVariant {
  /// Ordinary question list (Sessions 3-9).
  standard,

  /// Session 10 LEARN — "Chemistry Power-Up": four topic cards.
  powerUpCards,

  /// Session 10 EXPLORE — "Atom Detective Cases": numbered cases.
  caseCards,

  /// Session 10 PLAY — "Atom Guardian Final Arena": three rounds.
  arenaRounds,
}

class QuizPayload extends ActivityPayload {
  final List<SessionQuestion> questions;
  final ScoreRules rules;
  final int? secondsPerQuestion;
  final bool reviewAllowed;
  final QuizVariant variant;

  /// Round names for [QuizVariant.arenaRounds].
  final List<String> roundTitles;

  /// Balance-it tasks run before the questions.
  ///
  /// PDF page 37, Session 7 PLAY "Make the Atoms Equal": students "are given an
  /// unbalanced chemical equation and choose or enter the correct coefficients
  /// to balance it", and the page prints five such equations as its sample
  /// questions before the ten multiple-choice items.
  ///
  /// Only Session 7 PLAY sets this. The source prints no point value for these
  /// tasks, so they are required but unscored — see
  /// `AUDIT_stage_f_visual_design.md`.
  final List<BalanceChallenge> balanceTasks;
  final List<DifficultyOption>? difficultyOptions;
  final String? initialDifficulty;

  const QuizPayload(
    this.questions,
    this.rules, {
    this.secondsPerQuestion,
    this.reviewAllowed = true,
    this.variant = QuizVariant.standard,
    this.roundTitles = const [],
    this.balanceTasks = const [],
    this.difficultyOptions,
    this.initialDifficulty,
  });
}

/// True/false speed round (Session 2 "Atom Inspector").
class ClaimGamePayload extends ActivityPayload {
  final List<AtomCountClaim> claims;
  final int secondsPerClaim;
  const ClaimGamePayload(this.claims, {this.secondsPerClaim = 20});
}

/// Timed matching board (Session 1 PLAY, Session 4 PLAY).
class MatchGamePayload extends ActivityPayload {
  final List<MatchPair> pairs;
  final int boardSize;
  final int secondsPerRound;
  final bool timed;

  const MatchGamePayload(
    this.pairs, {
    this.boardSize = 4,
    this.secondsPerRound = 90,
    this.timed = true,
  });
}

// --- shared ----------------------------------------------------------------

/// All equation atom counts for an equation, engine-derived.
Map<String, int> sideCounts(List<Substance> side) {
  final counts = <String, int>{};
  for (final substance in side) {
    substance.totalAtomCounts.forEach((symbol, count) {
      counts[symbol] = (counts[symbol] ?? 0) + count;
    });
  }
  return counts;
}
