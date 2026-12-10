import 'package:flutter/foundation.dart';
import '../models/quiz_question.dart';
import '../data/quiz_repository.dart';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

enum QuizState { active, reviewing, completed }

class QuizController extends ChangeNotifier {
  late List<QuizQuestion> _questions;
  int _currentIndex = 0;

  // Maps question index to the chosen choice index
  final Map<int, int> _selectedAnswers = {};
  QuizState _state = QuizState.active;

  QuizController() {
    _initQuiz();
  }

  void _initQuiz() {
    _questions = QuizRepository.getQuestions();
    _currentIndex = 0;
    _selectedAnswers.clear();
    _state = QuizState.active;
  }

  int get currentIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  QuizQuestion get currentQuestion => _questions[_currentIndex];
  int? get currentSelectedAnswer => _selectedAnswers[_currentIndex];
  QuizState get state => _state;
  bool get isReviewing => _state == QuizState.reviewing;
  bool get isCompleted => _state == QuizState.completed;

  // The number of correctly answered questions
  int get score {
    int s = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i].correctChoiceIndex) {
        s++;
      }
    }
    return s;
  }

  void selectAnswer(int choiceIndex) {
    if (_state != QuizState.active) return;
    _selectedAnswers[_currentIndex] = choiceIndex;
    AudioController.instance.playSfx(SfxType.cardTap);
    notifyListeners();
  }

  bool submitAnswer() {
    if (_state != QuizState.active) return false;

    // Must select an answer to submit
    if (!_selectedAnswers.containsKey(_currentIndex)) {
      return false;
    }

    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      AudioController.instance.playSfx(SfxType.buttonTap);
    } else {
      _state = QuizState.completed;
      final percentage = (score / _questions.length * 100).round();
      ProgressController.instance.updateQuizScore(percentage);
      AudioController.instance.playSfx(SfxType.quizSubmit);
    }
    notifyListeners();
    return true;
  }

  void beginReview() {
    if (_state == QuizState.completed) {
      _state = QuizState.reviewing;
      _currentIndex = 0;
      AudioController.instance.playSfx(SfxType.buttonTap);
      notifyListeners();
    }
  }

  void goToReviewQuestion(int index) {
    if (_state == QuizState.reviewing &&
        index >= 0 &&
        index < _questions.length) {
      _currentIndex = index;
      final q = _questions[_currentIndex];
      final ans = _selectedAnswers[_currentIndex];
      if (ans == q.correctChoiceIndex) {
        AudioController.instance.playSfx(SfxType.correct);
      } else {
        AudioController.instance.playSfx(SfxType.incorrect);
      }
      notifyListeners();
    }
  }

  void resetQuiz() {
    _initQuiz();
    notifyListeners();
  }
}
