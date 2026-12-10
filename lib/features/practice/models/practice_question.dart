import '../../../chemistry/models/equation.dart';

enum Difficulty { easy, medium, hard }

class PracticeQuestion {
  final int id;
  final Equation equation;
  final Difficulty difficulty;
  final List<String> hints;

  const PracticeQuestion({
    required this.id,
    required this.equation,
    required this.difficulty,
    this.hints = const [],
  });
}
