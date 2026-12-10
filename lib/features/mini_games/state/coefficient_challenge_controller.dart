import 'package:flutter/foundation.dart';
import '../../../chemistry/models/equation.dart';
import '../../../chemistry/validation/validator.dart';
import '../data/coefficient_challenge_repository.dart';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

class CoefficientChallengeController extends ChangeNotifier {
  late List<Equation> _challenges;
  int _currentIndex = 0;
  late Equation _currentEquation;
  bool _hasSubmitted = false;
  bool _isCorrect = false;
  String _feedbackMessage = '';
  int _score = 0;

  CoefficientChallengeController() {
    _initGame();
  }

  void _initGame() {
    _challenges = CoefficientChallengeRepository.getChallenges();
    _currentIndex = 0;
    _score = 0;
    _loadChallenge();
  }

  void _loadChallenge() {
    final baseEq = _challenges[_currentIndex];
    final allOnes = List.filled(
      baseEq.reactants.length + baseEq.products.length,
      1,
    );
    _currentEquation = baseEq.copyWithCoefficients(allOnes);
    _hasSubmitted = false;
    _isCorrect = false;
    _feedbackMessage = '';
    notifyListeners();
  }

  int get totalChallenges => _challenges.length;
  int get currentIndex => _currentIndex;
  Equation get currentEquation => _currentEquation;
  bool get hasSubmitted => _hasSubmitted;
  bool get isCorrect => _isCorrect;
  String get feedbackMessage => _feedbackMessage;
  int get score => _score;
  bool get isCompleted =>
      _hasSubmitted && _isCorrect && _currentIndex == _challenges.length - 1;

  void updateReactantCoefficient(int index, int newCoefficient) {
    if (newCoefficient < 1 || _hasSubmitted && _isCorrect) {
      return; // lock if solved
    }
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
    _hasSubmitted = false;
    notifyListeners();
  }

  void updateProductCoefficient(int index, int newCoefficient) {
    if (newCoefficient < 1 || _hasSubmitted && _isCorrect) return;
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
    _hasSubmitted = false;
    notifyListeners();
  }

  void submitAnswer() {
    final result = EquationValidator.validate(_currentEquation);
    _isCorrect = result.isBalanced;
    _hasSubmitted = true;

    if (_isCorrect) {
      _feedbackMessage = 'Balanced!';
      _score++;
      if (isCompleted) {
        AudioController.instance.playSfx(SfxType.gameComplete);
        ProgressController.instance.completeMiniGame();
      } else {
        AudioController.instance.playSfx(SfxType.correct);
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
        _feedbackMessage = 'Equation is not balanced.';
      }
    }
    notifyListeners();
  }

  void nextChallenge() {
    if (_currentIndex < _challenges.length - 1) {
      _currentIndex++;
      _loadChallenge();
    }
  }

  void resetGame() {
    _initGame();
    notifyListeners();
  }
}
