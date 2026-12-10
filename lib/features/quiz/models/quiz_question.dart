class QuizQuestion {
  final int id;
  final String category;
  final String text;
  final List<String> choices;
  final int correctChoiceIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.category,
    required this.text,
    required this.choices,
    required this.correctChoiceIndex,
    required this.explanation,
  });
}
