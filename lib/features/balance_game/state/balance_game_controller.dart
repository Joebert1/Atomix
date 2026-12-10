import 'package:flutter/foundation.dart';
import '../../../chemistry/models/equation.dart';
import '../../../chemistry/validation/validator.dart';
import '../models/balance_game_challenge.dart';
import '../data/balance_game_repository.dart';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

class BalanceGameController extends ChangeNotifier {
  Difficulty _difficulty = Difficulty.easy;
  List<BalanceGameChallenge> _challenges = [];
  int _currentIndex = 0;

  late Equation _currentEquation;
  int _hintLevel = 0;
  bool _isBalanced = false;
  bool _showFeedback = false;
  String _feedbackMessage = '';
  int _score = 0;
  bool _alreadyAwarded = false;

  BalanceGameController() {
    _loadChallenges();
  }

  Difficulty get difficulty => _difficulty;
  int get currentIndex => _currentIndex;
  int get totalChallenges => _challenges.length;
  BalanceGameChallenge get currentChallenge => _challenges[_currentIndex];
  Equation get currentEquation => _currentEquation;
  int get hintLevel => _hintLevel;
  bool get isBalanced => _isBalanced;
  bool get showFeedback => _showFeedback;
  String get feedbackMessage => _feedbackMessage;
  int get score => _score;

  void setDifficulty(Difficulty diff) {
    if (_difficulty == diff) return;
    _difficulty = diff;
    _loadChallenges();
  }

  void _loadChallenges() {
    _challenges = BalanceGameRepository.getChallenges(_difficulty);
    _currentIndex = 0;
    _initChallenge();
  }

  void _initChallenge() {
    final baseEq = currentChallenge.equation;
    final allOnes = List.filled(
      baseEq.reactants.length + baseEq.products.length,
      1,
    );
    _currentEquation = baseEq.copyWithCoefficients(allOnes);

    _hintLevel = 0;
    _isBalanced = false;
    _showFeedback = false;
    _feedbackMessage = '';
    _alreadyAwarded = false;

    // Live update atom counts but do not mark success
    _updateAtomComparison();
    notifyListeners();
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
    _updateAtomComparison();
    AudioController.instance.playSfx(SfxType.scaleMove);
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
    _updateAtomComparison();
    AudioController.instance.playSfx(SfxType.scaleMove);
    notifyListeners();
  }

  void _updateAtomComparison() {
    final result = EquationValidator.validate(_currentEquation);
    _isBalanced = result.isBalanced;
    _showFeedback =
        false; // clear feedback when they are actively changing things
  }

  void checkBalance() {
    final result = EquationValidator.validate(_currentEquation);
    _isBalanced = result.isBalanced;
    _showFeedback = true;

    if (_isBalanced) {
      AudioController.instance.playSfx(SfxType.correct);
      _feedbackMessage = 'Balanced!';
      if (!_alreadyAwarded) {
        _alreadyAwarded = true;
        _score += (10 - _hintLevel * 2);
        ProgressController.instance.completeBalanceGameChallenge();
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
        _feedbackMessage = 'Keep balancing.';
      }
    }
    notifyListeners();
  }

  void nextChallenge() {
    if (_currentIndex < _challenges.length - 1) {
      AudioController.instance.playSfx(SfxType.buttonTap);
      _currentIndex++;
      _initChallenge();
    }
  }

  void showHint() {
    if (_hintLevel < currentChallenge.hints.length) {
      AudioController.instance.playSfx(SfxType.hint);
      _hintLevel++;
      notifyListeners();
    }
  }

  void resetChallenge() {
    _initChallenge();
  }
}
