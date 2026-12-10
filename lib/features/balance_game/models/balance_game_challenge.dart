import '../../../chemistry/models/equation.dart';

enum Difficulty { easy, medium, hard, expert }

class BalanceGameChallenge {
  final int id;
  final Equation equation;
  final Difficulty difficulty;
  final List<String> hints;

  const BalanceGameChallenge({
    required this.id,
    required this.equation,
    required this.difficulty,
    this.hints = const [],
  });
}
