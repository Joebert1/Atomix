import 'package:flutter/material.dart';
import '../data/reaction_match_repository.dart';
import 'dart:math';
import '../../progress/state/progress_controller.dart';
import '../../../core/audio/audio_controller.dart';

class MatchCard {
  final int pairId;
  final String text;
  final bool isReactant;

  MatchCard({
    required this.pairId,
    required this.text,
    required this.isReactant,
  });
}

class ReactionMatchController extends ChangeNotifier {
  final List<ReactionMatchPair> _allPairs;
  final List<MatchCard> _cards = [];
  final Set<int> _matchedPairIds = {};
  int? _firstSelectedIdx;

  int _score = 0;
  bool _isCompleted = false;

  List<MatchCard> get cards => _cards;
  Set<int> get matchedPairIds => _matchedPairIds;
  int? get firstSelectedIdx => _firstSelectedIdx;
  int get score => _score;
  bool get isCompleted => _isCompleted;

  ReactionMatchController() : _allPairs = ReactionMatchRepository.getPairs() {
    _initGame();
  }

  void _initGame() {
    _score = 0;
    _matchedPairIds.clear();
    _firstSelectedIdx = null;
    _isCompleted = false;

    // Pick 4 random pairs
    final r = Random();
    final shuffledPairs = List<ReactionMatchPair>.from(_allPairs)..shuffle(r);
    final selectedPairs = shuffledPairs.take(4).toList();

    _cards.clear();
    for (var p in selectedPairs) {
      _cards.add(
        MatchCard(pairId: p.id, text: p.reactantsStr, isReactant: true),
      );
      _cards.add(
        MatchCard(pairId: p.id, text: p.productsStr, isReactant: false),
      );
    }
    _cards.shuffle(r);

    notifyListeners();
  }

  void resetGame() {
    _initGame();
  }

  void selectCard(int index) {
    if (_isCompleted) return;
    if (_matchedPairIds.contains(_cards[index].pairId)) return;
    if (index == _firstSelectedIdx) return; // Can't select same card twice

    if (_firstSelectedIdx == null) {
      // First card selected
      _firstSelectedIdx = index;
      AudioController.instance.playSfx(SfxType.cardTap);
      notifyListeners();
    } else {
      // Second card selected
      final firstCard = _cards[_firstSelectedIdx!];
      final secondCard = _cards[index];

      if (firstCard.pairId == secondCard.pairId &&
          firstCard.isReactant != secondCard.isReactant) {
        // Match!
        _matchedPairIds.add(firstCard.pairId);
        _score += 10;

        if (_matchedPairIds.length == 4) {
          _isCompleted = true;
          ProgressController.instance.completeMiniGame();
          AudioController.instance.playSfx(SfxType.gameComplete);
        } else {
          AudioController.instance.playSfx(SfxType.correct);
        }
      } else {
        // Mismatch
        _score = (_score - 2).clamp(0, 100);
        AudioController.instance.playSfx(SfxType.incorrect);
      }

      _firstSelectedIdx = null;
      notifyListeners();
    }
  }
}
