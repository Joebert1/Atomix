import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/chemistry/balancing/balancer.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/chemistry/validation/validator.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/tpi_session.dart';
import 'package:atomix/features/sessions/utils/chemistry_text.dart';

void main() {
  group('Session catalog structure', () {
    test('1. Catalog exposes exactly ten sessions numbered 1..10', () {
      expect(SessionCatalog.sessionCount, 10);
      expect(SessionCatalog.sessions.map((s) => s.number).toList(), [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
      ]);
    });

    test('2. Session titles match the PDF chunk titles', () {
      const expected = [
        'Chemical Formulas and Symbols',
        'Counting Atoms',
        'Subscripts and Coefficients',
        'Rearrangement of Atoms',
        'Chemical Reactions',
        'Law of Conservation of Mass',
        'Introduction to Balancing',
        'Balancing Simple Equations',
        'Balancing Complex Equations',
        'Mastery Challenge',
      ];
      expect(SessionCatalog.sessions.map((s) => s.title).toList(), expected);
    });

    test(
      '3. Every session defines LEARN, EXPLORE, SIMULATE, PLAY in order',
      () {
        for (final session in SessionCatalog.sessions) {
          expect(
            session.kinds,
            ActivityKind.values,
            reason: 'Session ${session.number} has the wrong activity order',
          );
        }
      },
    );

    test('4. Every session has objectives, a badge and source pages', () {
      for (final session in SessionCatalog.sessions) {
        expect(session.objectives, isNotEmpty);
        expect(session.completionBadge, isNotEmpty);
        expect(session.sourcePages, startsWith('PDF page'));
        for (final activity in session.activities) {
          expect(activity.title, isNotEmpty);
          expect(activity.instruction, isNotEmpty);
          expect(activity.sourcePages, isNotEmpty);
        }
      }
    });

    test('5. sessionAt / byId / tryById resolve consistently', () {
      for (var n = 1; n <= 10; n++) {
        final byNumber = SessionCatalog.sessionAt(n);
        expect(SessionCatalog.byId(byNumber.id), same(byNumber));
        expect(SessionCatalog.tryById(byNumber.id), same(byNumber));
      }
      expect(SessionCatalog.tryById('nope'), isNull);
      expect(() => SessionCatalog.sessionAt(0), throwsRangeError);
      expect(() => SessionCatalog.sessionAt(11), throwsRangeError);
      expect(() => SessionCatalog.byId('nope'), throwsArgumentError);
    });

    test('6. Legacy lesson_N ids map onto session_N ids', () {
      expect(SessionCatalog.normalizeLessonId('lesson_1'), 'session_1');
      expect(SessionCatalog.normalizeLessonId('lesson_7'), 'session_7');
      expect(SessionCatalog.normalizeLessonId('session_3'), 'session_3');
      expect(SessionCatalog.normalizeLessonId('lesson_99'), 'lesson_99');
    });
  });

  group('No duplicated content across sessions', () {
    test('7. Question ids are unique across the whole catalog', () {
      final seen = <String>[];
      for (final activity in SessionCatalog.allActivities) {
        final payload = activity.payload;
        if (payload is QuizPayload) {
          seen.addAll(payload.questions.map((q) => q.id));
        }
      }
      expect(seen, isNotEmpty);
      expect(
        seen.toSet().length,
        seen.length,
        reason:
            'Duplicate question ids: '
            '${seen.where((e) => seen.where((x) => x == e).length > 1).toSet()}',
      );
    });

    test('8. Balance challenge ids are unique across the whole catalog', () {
      final seen = <String>[];
      for (final activity in SessionCatalog.allActivities) {
        final payload = activity.payload;
        if (payload is BalanceSimPayload) {
          seen.addAll(payload.challenges.map((c) => c.id));
        }
      }
      expect(seen.toSet().length, seen.length);
    });

    test('9. Classification item ids are unique', () {
      final seen = <String>[];
      for (final activity in SessionCatalog.allActivities) {
        final payload = activity.payload;
        if (payload is ClassifyPayload) {
          seen.addAll(payload.balanceItems.map((c) => c.id));
          seen.addAll(payload.roleItems.map((c) => c.id));
        }
      }
      expect(seen.toSet().length, seen.length);
    });

    test('10. No activity payload is empty', () {
      for (final session in SessionCatalog.sessions) {
        for (final activity in session.activities) {
          final payload = activity.payload;
          var count = 0;
          switch (payload) {
            case LessonPayload(:final blocks):
              count = blocks.length;
            case RevealCardsPayload(:final cards):
              count = cards.length;
            case GuidedBalancePayload(:final steps):
              count = steps.length;
            case SymbolBrowsePayload(:final facts):
              count = facts.length;
            case ClassifyPayload(:final itemCount):
              count = itemCount;
            case AtomCounterPayload(:final questions):
              count = questions.length;
            case ReactionBenchPayload(:final challenges):
              count = challenges.length;
            case BalanceSimPayload(:final challenges):
              count = challenges.length;
            case FormulaBuildPayload(:final challenges):
              count = challenges.length;
            case RearrangePayload(:final challenges):
              count = challenges.length;
            case AtomBuilderPayload(:final facts):
              count = facts.length;
            case QuizPayload(:final questions):
              count = questions.length;
            case ClaimGamePayload(:final claims):
              count = claims.length;
            case MatchGamePayload(:final pairs):
              count = pairs.length;
          }
          expect(
            count,
            greaterThan(0),
            reason:
                'Session ${session.number} ${activity.kind.label} payload is '
                'empty',
          );
        }
      }
    });
  });

  group('Answer keys are valid', () {
    test('11. Every multiple-choice key points at a real choice', () {
      for (final session in SessionCatalog.sessions) {
        for (final activity in session.activities) {
          final payload = activity.payload;
          if (payload is! QuizPayload) continue;
          for (final question in payload.questions) {
            expect(
              question.correctIndex,
              inInclusiveRange(0, question.choices.length - 1),
            );
            expect(question.explanation, isNotEmpty);
            expect(
              question.correctChoice,
              question.choices[question.correctIndex],
            );
            final unique = question.choices.map((c) => c.toLowerCase()).toSet();
            expect(
              unique.length,
              question.choices.length,
              reason: '${question.id} has duplicate choices',
            );
          }
        }
      }
    });

    test('12. Quiz maxScore equals points x question count', () {
      for (final session in SessionCatalog.sessions) {
        for (final activity in session.activities) {
          final payload = activity.payload;
          if (payload is! QuizPayload) continue;
          expect(
            payload.rules.maxScore,
            payload.rules.pointsPerItem * payload.questions.length,
            reason: 'Session ${session.number} quiz scoring is inconsistent',
          );
          expect(payload.rules.bands, isNotEmpty);
          // Bands must be ordered high to low so bandFor() resolves correctly.
          for (var i = 1; i < payload.rules.bands.length; i++) {
            expect(
              payload.rules.bands[i - 1].minScore,
              greaterThan(payload.rules.bands[i].minScore),
            );
          }
        }
      }
    });

    test('13. Session 10 mastery bands follow the source scoring', () {
      final s10 = SessionCatalog.sessionAt(10);
      expect(s10.masteryBands.map((b) => b.minScore).toList(), [90, 70, 50, 0]);
      final band = s10.masteryBands.firstWhere((b) => b.minScore == 90);
      expect(band.label, 'Master Balancer');
      expect(band.badge, 'Master Balancer');
    });

    test('14. Session 9 mastery bands follow the source scoring', () {
      final s9 = SessionCatalog.sessionAt(9);
      expect(s9.masteryBands.map((b) => b.minScore).toList(), [45, 35, 25, 0]);
    });
  });

  group('Chemistry correctness of session content', () {
    test(
      '15. Every balance challenge is solvable and formulas are preserved',
      () {
        for (final session in SessionCatalog.sessions) {
          for (final activity in session.activities) {
            final payload = activity.payload;
            if (payload is! BalanceSimPayload) continue;

            for (final challenge in payload.challenges) {
              final originalFormulas = [
                ...challenge.equation.reactants.map(
                  (s) => s.formula.toString(),
                ),
                ...challenge.equation.products.map((s) => s.formula.toString()),
              ];

              final result = EquationBalancer.balance(challenge.equation);
              expect(
                result.success,
                isTrue,
                reason: '${challenge.id} cannot be balanced',
              );
              expect(
                EquationValidator.validate(result.balancedEquation!).isBalanced,
                isTrue,
              );

              final balancedFormulas = [
                ...result.balancedEquation!.reactants.map(
                  (s) => s.formula.toString(),
                ),
                ...result.balancedEquation!.products.map(
                  (s) => s.formula.toString(),
                ),
              ];
              expect(
                balancedFormulas,
                originalFormulas,
                reason: '${challenge.id} altered a chemical formula',
              );
            }
          }
        }
      },
    );

    test('16. Engine solutions match the answer keys printed in the PDF', () {
      // The PDF states these coefficient sets explicitly.
      const expected = <String, List<int>>{
        's6-b1': [2, 1, 2], // H2 + O2 -> H2O
        's6-b2': [1, 3, 2], // N2 + H2 -> NH3
        's6-b3': [2, 1, 2], // Na + Cl2 -> NaCl
        's8-b1': [2, 1, 2], // Formation of Water
        's8-b2': [2, 1, 2], // Formation of Sodium Chloride
        's8-b3': [4, 3, 2], // Formation of Iron(III) Oxide
        's9-b1': [4, 3, 2], // Fe + O2 -> Fe2O3
        's9-b2': [2, 2, 3], // KClO3 -> KCl + O2
        's9-b3': [1, 5, 3, 4], // C3H8 + O2 -> CO2 + H2O
        's10-b1': [2, 1, 2], // H2 + O2 -> H2O
        's10-b2': [4, 3, 2], // Fe + O2 -> Fe2O3
        's10-b3': [1, 3, 2], // N2 + H2 -> NH3
        's10-b4': [4, 3, 2], // Al + O2 -> Al2O3   (CV-01 replacement)
        's10-b5': [2, 2, 3], // KClO3 -> KCl + O2
      };

      final found = <String, List<int>>{};
      for (final activity in SessionCatalog.allActivities) {
        final payload = activity.payload;
        if (payload is BalanceSimPayload) {
          for (final challenge in payload.challenges) {
            found[challenge.id] = challenge.solutionCoefficients;
          }
        }
      }

      expected.forEach((id, coefficients) {
        expect(found.containsKey(id), isTrue, reason: 'missing challenge $id');
        expect(found[id], coefficients, reason: '$id coefficients changed');
      });
    });

    test('17. CV-01: Session 10 challenge 4 is the Al equation, not KClO3', () {
      final s10 = SessionCatalog.sessionAt(10);
      final payload = s10.simulate.payload as BalanceSimPayload;
      final byId = {for (final c in payload.challenges) c.id: c};

      final replaced = byId['s10-b4']!;
      expect(replaced.title, contains('Al'));
      expect(replaced.equation.reactants.map((s) => s.formula.toString()), [
        'Al',
        'O2',
      ]);
      expect(replaced.solutionCoefficients, [4, 3, 2]);

      // Challenge 5 keeps the original KClO3 content and the corrected,
      // un-truncated feedback.
      final chlorate = byId['s10-b5']!;
      expect(chlorate.equation.reactants.map((s) => s.formula.toString()), [
        'KClO3',
      ]);
      expect(chlorate.solutionCoefficients, [2, 2, 3]);
      expect(chlorate.incorrectFeedback, contains('chlorine'));
      expect(chlorate.incorrectFeedback, isNot(contains('chlori ')));
    });

    test(
      '18. CV-03: Session 8 knowledge content includes the recovered Q5',
      () {
        // The source printed a 5-item key against a 4-item list; Q5 is restored
        // as the conservation question answered "Six".
        final s8 = SessionCatalog.sessionAt(8);
        final payload = s8.learn.payload as RevealCardsPayload;
        expect(payload.cards.length, 4);
        expect(payload.showAtomCountEquation, isNotNull);
        final counts = EquationValidator.countSide(
          payload.showAtomCountEquation!.reactants,
        );
        expect(counts['H'], 2);
        expect(counts['O'], 2);
        final products = EquationValidator.countSide(
          payload.showAtomCountEquation!.products,
        );
        expect(products['H'], 2);
        expect(products['O'], 1);
      },
    );

    test(
      '19. CV-04: Session 9 verification names the missing oxygen symbol',
      () {
        final s9 = SessionCatalog.sessionAt(9);
        final payload = s9.learn.payload as GuidedBalancePayload;
        expect(payload.verification, contains('Fe = 4'));
        expect(payload.verification, contains('O = 6'));

        // The last guided step reaches the balanced equation the source states.
        final last = payload.steps.last;
        expect(last.coefficients, [4, 3, 2]);
        final eq = EquationHelper.copyWith(payload.equation, last.coefficients);
        expect(EquationValidator.validate(eq).isBalanced, isTrue);
      },
    );

    test('20. Classification ground truth is engine-derived', () {
      for (final activity in SessionCatalog.allActivities) {
        final payload = activity.payload;
        if (payload is! ClassifyPayload) continue;
        for (final item in payload.balanceItems) {
          final actual = EquationValidator.validate(item.equation).isBalanced;
          expect(item.isBalanced, actual);
        }
      }
    });

    test(
      '21. Atom-count answers come from the engine and appear in choices',
      () {
        for (final activity in SessionCatalog.allActivities) {
          final payload = activity.payload;
          if (payload is! AtomCounterPayload) continue;
          for (final question in payload.questions) {
            expect(
              question.correctCount,
              question.substance.totalAtomCounts[question.symbol],
            );
            expect(
              question.choices[question.correctIndex],
              '${question.correctCount}',
            );
          }
        }
      },
    );

    test('22. Atom Inspector claims are engine-derived', () {
      final s2 = SessionCatalog.sessionAt(2);
      final payload = s2.play.payload as ClaimGamePayload;
      expect(payload.claims, isNotEmpty);
      expect(
        payload.claims.map((c) => c.isTrue).toSet(),
        {true, false},
        reason: 'Claims should include both TRUE and FALSE cases',
      );

      for (final claim in payload.claims) {
        expect(claim.isTrue, claim.actualCount == claim.claimedCount);
        expect(claim.explanation, isNotEmpty);
      }
    });

    test('23. Rearrange challenges conserve atoms (constructor enforces)', () {
      for (final activity in SessionCatalog.allActivities) {
        final payload = activity.payload;
        if (payload is RearrangePayload) {
          for (final challenge in payload.challenges) {
            expect(challenge.totalReactantAtoms, challenge.totalProductAtoms);
          }
        }
      }
    });

    test('24. Formula-build targets are reachable and start unsolved', () {
      final s3 = SessionCatalog.sessionAt(3);
      final payload = s3.simulate.payload as FormulaBuildPayload;
      expect(payload.banner, contains('not balancing'));
      expect(payload.challenges, isNotEmpty);

      for (final challenge in payload.challenges) {
        // A plain 1:1 build never reaches the target by accident.
        expect(challenge.isCorrect(1, 1), isFalse);
        // And the documented answer works.
        final solutions = <List<int>>[];
        for (var c = 1; c <= challenge.maxCoefficient; c++) {
          for (var sub = 1; sub <= challenge.maxSubscript; sub++) {
            if (challenge.isCorrect(c, sub)) solutions.add([c, sub]);
          }
        }
        expect(
          solutions,
          isNotEmpty,
          reason: '${challenge.id} has no solution',
        );
      }
    });

    test(
      '25. Session 3 construction targets include the source Q2 example',
      () {
        final s3 = SessionCatalog.sessionAt(3);
        final payload = s3.simulate.payload as FormulaBuildPayload;
        final twelve = payload.challenges.firstWhere(
          (c) => c.targetAtomCount == 12 && c.symbol == 'O',
        );
        expect(twelve.isCorrect(6, 2), isTrue);
        expect(twelve.explanation, contains('6 \u00D7 2 = 12'));
      },
    );

    test('26. Parenthesised formulas from the source parse correctly', () {
      expect(FormulaParser.parse('Al2(SO4)3').atomCounts, {
        'Al': 2,
        'S': 3,
        'O': 12,
      });
      expect(FormulaParser.parse('(SO4)3').atomCounts, {'S': 3, 'O': 12});
      expect(FormulaParser.parse('Ca(OH)2').atomCounts, {
        'Ca': 1,
        'O': 2,
        'H': 2,
      });
    });

    test('27. Unbalanced classification sets match the source verdicts', () {
      Map<bool, int> tallyForSession(int number) {
        final session = SessionCatalog.sessionAt(number);
        final payload = session.explore.payload as ClassifyPayload;
        final tally = <bool, int>{};
        for (final item in payload.balanceItems) {
          tally[item.isBalanced] = (tally[item.isBalanced] ?? 0) + 1;
        }
        return tally;
      }

      // Session 8 Atom Detective: one "Not Balanced", four "Balanced".
      expect(tallyForSession(8), {false: 1, true: 4});
      // Session 9 Imbalance Scanner: the source lists all five as not balanced.
      expect(tallyForSession(9), {false: 5});
      // Session 6 EXPLORE mirrors the five worked LEARN equations: one
      // unbalanced and four balanced, so students practise both verdicts.
      expect(tallyForSession(6), {false: 1, true: 4});
      // Session 7 EXPLORE lists balance-these starting points, all unbalanced.
      expect(tallyForSession(7), {false: 5});
    });
  });

  group('Chemistry text formatting', () {
    test('28. Subscripts are rendered, coefficients are not', () {
      expect(prettyFormula('H2O'), 'H\u2082O');
      expect(prettyFormula('Fe2O3'), 'Fe\u2082O\u2083');
      expect(prettyFormula('C6H12O6'), 'C\u2086H\u2081\u2082O\u2086');
      expect(prettyFormula('2H2O'), '2H\u2082O');
      expect(prettyFormula('KClO3'), 'KClO\u2083');
      expect(prettyFormula('Al2(SO4)3'), 'Al\u2082(SO\u2084)\u2083');
    });

    test('29. Atom counts are ordered with the most abundant atom first', () {
      expect(formatAtomCounts({'O': 1, 'H': 2}), 'H: 2   O: 1');
      expect(
        formatAtomCounts({'Al': 2, 'S': 3, 'O': 12}),
        'O: 12   S: 3   '
        'Al: 2',
      );
    });

    test('30. GCD helper is correct', () {
      expect(greatestCommonDivisor([4, 3, 2]), 1);
      expect(greatestCommonDivisor([8, 6, 4]), 2);
      expect(greatestCommonDivisor([7]), 7);
    });
  });
}

/// Tiny helper so the guided-step test can apply coefficients to an equation.
class EquationHelper {
  static Equation copyWith(Equation equation, List<int> coefficients) =>
      equation.copyWithCoefficients(coefficients);
}
