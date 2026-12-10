import 'package:flutter/foundation.dart';
import '../../../chemistry/models/equation.dart';
import '../../../chemistry/validation/validator.dart';
import '../models/practice_question.dart';
import '../data/practice_repository.dart';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

class PracticeController extends ChangeNotifier {
  Difficulty _difficulty = Difficulty.easy;
  List<PracticeQuestion> _questions = [];
  int _currentIndex = 0;

  late Equation _currentEquation;
  int _hintLevel = 0;
  bool _showFeedback = false;
  String _feedbackMessage = '';
  bool _isCorrect = false;

  PracticeController() {
    _loadQuestions();
  }

  Difficulty get difficulty => _difficulty;
  PracticeQuestion get currentQuestion => _questions[_currentIndex];
  Equation get currentEquation => _currentEquation;
  int get currentIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  int get hintLevel => _hintLevel;
  bool get showFeedback => _showFeedback;
  String get feedbackMessage => _feedbackMessage;
  bool get isCorrect => _isCorrect;

  void setDifficulty(Difficulty diff) {
    if (_difficulty == diff) return;
    _difficulty = diff;
    _loadQuestions();
  }

  void _loadQuestions() {
    _questions = PracticeRepository.getQuestionsForDifficulty(_difficulty);
    _currentIndex = 0;
    _initCurrentQuestion();
  }

  bool _alreadyAwarded = false;

  void _initCurrentQuestion() {
    // We clone the base equation so we start with all coefficients at 1.
    final baseEq = currentQuestion.equation;
    final allOnes = List.filled(
      baseEq.reactants.length + baseEq.products.length,
      1,
    );
    _currentEquation = baseEq.copyWithCoefficients(allOnes);
    _hintLevel = 0;
    _showFeedback = false;
    _feedbackMessage = '';
    _isCorrect = false;
    _alreadyAwarded = false;
    notifyListeners();
  }

  void goToQuestion(int index) {
    if (index < 0 || index >= _questions.length) return;
    _currentIndex = index;
    _initCurrentQuestion();
  }

  void updateReactantCoefficient(int index, int newCoefficient) {
    if (newCoefficient < 1) return;
    final rList = List<int>.generate(
      _currentEquation.reactants.length,
      (i) => i == index
          ? newCoefficient
          : _currentEquation.reactants[i].coefficient,
    );
    final pList = _currentEquation.products.map((e) => e.coefficient).toList();
    _currentEquation = _currentEquation.copyWithCoefficients([
      ...rList,
      ...pList,
    ]);
    _showFeedback = false;
    notifyListeners();
  }

  void updateProductCoefficient(int index, int newCoefficient) {
    if (newCoefficient < 1) return;
    final rList = _currentEquation.reactants.map((e) => e.coefficient).toList();
    final pList = List<int>.generate(
      _currentEquation.products.length,
      (i) => i == index
          ? newCoefficient
          : _currentEquation.products[i].coefficient,
    );
    _currentEquation = _currentEquation.copyWithCoefficients([
      ...rList,
      ...pList,
    ]);
    _showFeedback = false;
    notifyListeners();
  }

  void checkAnswer() {
    final result = EquationValidator.validate(_currentEquation);

    _showFeedback = true;
    _isCorrect = result.isBalanced;

    if (result.isBalanced) {
      AudioController.instance.playSfx(SfxType.correct);
      _feedbackMessage = 'Perfectly balanced!';
      if (!_alreadyAwarded) {
        _alreadyAwarded = true;
        ProgressController.instance.completePracticeQuestions(1);
      }
    } else {
      AudioController.instance.playSfx(SfxType.incorrect);
      final mismatches = result.comparisons
          .where((c) => !c.isBalanced)
          .toList();
      if (mismatches.isNotEmpty) {
        final mismatch = mismatches.first;
        _feedbackMessage =
            '${mismatch.element} has ${mismatch.leftCount} atoms on the left but ${mismatch.rightCount} on the right.';
      } else {
        _feedbackMessage = 'Not balanced yet.';
      }
    }
    notifyListeners();
  }

  void showHint() {
    if (_hintLevel < currentQuestion.hints.length) {
      _hintLevel++;
      AudioController.instance.playSfx(SfxType.hint);
      notifyListeners();
    }
  }

  void resetQuestion() {
    _initCurrentQuestion();
  }
}
