import 'package:flutter/foundation.dart';
import '../data/count_atoms_repository.dart';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

class CountAtomsController extends ChangeNotifier {
  late List<CountAtomsQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedChoiceIndex;
  bool _hasSubmitted = false;
  int _score = 0;

  CountAtomsController() {
    _initGame();
  }

  void _initGame() {
    _questions = CountAtomsRepository.getQuestions();
    _currentIndex = 0;
    _score = 0;
    _selectedChoiceIndex = null;
    _hasSubmitted = false;
  }

  int get totalQuestions => _questions.length;
  int get currentIndex => _currentIndex;
  CountAtomsQuestion get currentQuestion => _questions[_currentIndex];
  int? get selectedChoiceIndex => _selectedChoiceIndex;
  bool get hasSubmitted => _hasSubmitted;
  bool get isCorrect =>
      _hasSubmitted &&
      _selectedChoiceIndex == currentQuestion.correctChoiceIndex;
  int get score => _score;
  bool get isCompleted =>
      _hasSubmitted && _currentIndex == _questions.length - 1;

  void selectAnswer(int index) {
    if (_hasSubmitted) return;
    _selectedChoiceIndex = index;
    AudioController.instance.playSfx(SfxType.cardTap);
    notifyListeners();
  }

  bool submitAnswer() {
    if (_hasSubmitted) return false;
    if (_selectedChoiceIndex == null) return false;

    _hasSubmitted = true;
    if (isCorrect) {
      _score++;
      if (isCompleted) {
        AudioController.instance.playSfx(SfxType.gameComplete);
      } else {
        AudioController.instance.playSfx(SfxType.correct);
      }
    } else {
      AudioController.instance.playSfx(SfxType.incorrect);
    }
    if (isCompleted) {
      ProgressController.instance.completeMiniGame();
    }
    notifyListeners();
    return true;
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      _selectedChoiceIndex = null;
      _hasSubmitted = false;
      notifyListeners();
    }
  }

  void resetGame() {
    _initGame();
    notifyListeners();
  }
}
