import 'package:flutter/material.dart';
import '../data/fix_equation_repository.dart';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

class FixEquationController extends ChangeNotifier {
  final List<FixEquationQuestion> _questions =
      FixEquationRepository.getQuestions();
  int _currentIndex = 0;
  int _score = 0;
  bool _isCompleted = false;

  int? _selectedChoiceIndex;
  bool _hasSubmitted = false;
  bool _isCorrect = false;

  int get currentIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  int get score => _score;
  bool get isCompleted => _isCompleted;
  FixEquationQuestion get currentQuestion => _questions[_currentIndex];
  int? get selectedChoiceIndex => _selectedChoiceIndex;
  bool get hasSubmitted => _hasSubmitted;
  bool get isCorrect => _isCorrect;

  void selectAnswer(int index) {
    if (_hasSubmitted) return;
    _selectedChoiceIndex = index;
    AudioController.instance.playSfx(SfxType.cardTap);
    notifyListeners();
  }

  void submitAnswer() {
    if (_selectedChoiceIndex == null || _hasSubmitted) return;

    _hasSubmitted = true;
    _isCorrect = _selectedChoiceIndex == currentQuestion.correctChoiceIndex;
    if (_isCorrect) {
      _score += 10;
      if (_currentIndex == totalQuestions - 1) {
        AudioController.instance.playSfx(SfxType.gameComplete);
      } else {
        AudioController.instance.playSfx(SfxType.correct);
      }
    } else {
      AudioController.instance.playSfx(SfxType.incorrect);
    }

    if (_currentIndex == totalQuestions - 1) {
      _isCompleted = true;
      ProgressController.instance.completeMiniGame();
    }

    notifyListeners();
  }

  void nextQuestion() {
    if (_currentIndex < totalQuestions - 1) {
      _currentIndex++;
      _selectedChoiceIndex = null;
      _hasSubmitted = false;
      _isCorrect = false;
      notifyListeners();
    }
  }

  void resetGame() {
    _currentIndex = 0;
    _score = 0;
    _isCompleted = false;
    _selectedChoiceIndex = null;
    _hasSubmitted = false;
    _isCorrect = false;
    notifyListeners();
  }
}
