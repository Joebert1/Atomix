import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/features/quiz/state/quiz_controller.dart';
import 'package:atomix/features/practice/state/practice_controller.dart';
import 'package:atomix/features/mini_games/state/reaction_match_controller.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Audio Assets Integrity & Registration', () {
    test('all 14 expected audio assets exist on disk with valid sizes', () {
      final audioDir = Directory('assets/audio');
      expect(audioDir.existsSync(), isTrue, reason: 'assets/audio must exist');

      final expectedFiles = [
        'music_background.mp3',
        'sfx_button_tap.mp3',
        'sfx_card_tap.mp3',
        'sfx_navigation.mp3',
        'sfx_correct.mp3',
        'sfx_incorrect.mp3',
        'sfx_coeff_inc.mp3',
        'sfx_coeff_dec.mp3',
        'sfx_scale_move.mp3',
        'sfx_hint.mp3',
        'sfx_quiz_submit.mp3',
        'sfx_lesson_complete.mp3',
        'sfx_game_complete.mp3',
        'sfx_element_select.mp3',
      ];

      for (final fn in expectedFiles) {
        final f = File('assets/audio/$fn');
        expect(f.existsSync(), isTrue, reason: 'Missing expected asset: $fn');
        expect(
          f.lengthSync(),
          greaterThan(500),
          reason: 'File $fn is suspiciously small (${f.lengthSync()} bytes)',
        );
      }
    });

    test('every SfxType enum value maps to an existing file in assets/audio', () {
      for (final type in SfxType.values) {
        final relPath = AudioController.assetPathForSfx(type);
        // relPath is e.g. 'audio/sfx_button_tap.mp3'
        final diskPath = 'assets/$relPath';
        final f = File(diskPath);
        expect(
          f.existsSync(),
          isTrue,
          reason:
              'SfxType.$type maps to $relPath, but $diskPath does not exist on disk.',
        );
      }
    });

    test('pubspec.yaml registers assets/audio/', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(
        pubspec.contains('- assets/audio/'),
        isTrue,
        reason: 'pubspec.yaml flutter: assets must include assets/audio/',
      );
    });
  });

  group('AudioController Preferences, Muting & Debounce', () {
    late AudioController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'soundOn': true,
        'musicOn': true,
      });
      final prefs = await SharedPreferences.getInstance();
      controller = AudioController.instance;
      controller.initForTesting(prefs);
    });

    test('initial state reflects preferences', () {
      expect(controller.soundOn, isTrue);
      expect(controller.musicOn, isTrue);
    });

    test('toggleSound updates state and listener', () {
      bool notified = false;
      controller.addListener(() => notified = true);

      controller.toggleSound();
      expect(controller.soundOn, isFalse);
      expect(notified, isTrue);

      controller.toggleSound();
      expect(controller.soundOn, isTrue);
    });

    test('toggleMusic updates state and listener', () {
      bool notified = false;
      controller.addListener(() => notified = true);

      controller.toggleMusic();
      expect(controller.musicOn, isFalse);
      expect(notified, isTrue);

      controller.toggleMusic();
      expect(controller.musicOn, isTrue);
    });

    test('muting sound effects prevents playback callback', () async {
      final playedSfx = <SfxType>[];
      controller.onSfxPlayedForTest = (type) => playedSfx.add(type);

      controller.toggleSound(); // Mute sound
      expect(controller.soundOn, isFalse);

      await controller.playSfx(SfxType.buttonTap);
      expect(
        playedSfx,
        isEmpty,
        reason: 'No SFX should play when sound is muted',
      );

      controller.toggleSound(); // Unmute sound
      expect(controller.soundOn, isTrue);

      await controller.playSfx(SfxType.buttonTap);
      expect(playedSfx, equals([SfxType.buttonTap]));
    });

    test('muting music prevents music playback callback', () async {
      String? playedPath;
      controller.onMusicPlayedForTest = (path) => playedPath = path;

      controller.toggleMusic(); // Mute music
      expect(controller.musicOn, isFalse);

      await controller.playMusic();
      expect(
        playedPath,
        isNull,
        reason: 'No music should play when music is muted',
      );

      controller.toggleMusic(); // Unmute music
      expect(controller.musicOn, isTrue);

      await controller.playMusic();
      expect(playedPath, equals('audio/music_background.mp3'));
    });

    test('rapid duplicate taps are debounced within cooldown window', () async {
      final playedSfx = <SfxType>[];
      controller.onSfxPlayedForTest = (type) => playedSfx.add(type);

      // Rapidly fire the identical SFX
      await controller.playSfx(SfxType.buttonTap);
      await controller.playSfx(SfxType.buttonTap);
      await controller.playSfx(SfxType.buttonTap);

      expect(
        playedSfx.length,
        equals(1),
        reason: 'Debounce must prevent rapid duplicate sound triggers',
      );

      // Different sound type is not blocked by another type
      await controller.playSfx(SfxType.cardTap);
      expect(playedSfx, equals([SfxType.buttonTap, SfxType.cardTap]));

      // After resetting debounce, buttonTap plays again
      controller.resetDebounce();
      await controller.playSfx(SfxType.buttonTap);
      expect(
        playedSfx,
        equals([SfxType.buttonTap, SfxType.cardTap, SfxType.buttonTap]),
      );
    });

    test(
      'disposeController terminates safely without unhandled error',
      () async {
        await expectLater(controller.disposeController(), completes);
      },
    );
  });

  group('Educational & UI Call Site Audio Interactions', () {
    late AudioController audio;
    final playedSfx = <SfxType>[];

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'soundOn': true,
        'musicOn': true,
      });
      final prefs = await SharedPreferences.getInstance();
      audio = AudioController.instance;
      audio.initForTesting(prefs);
      playedSfx.clear();
      audio.onSfxPlayedForTest = (type) => playedSfx.add(type);
    });

    test('QuizController triggers cardTap, buttonTap, and quizSubmit', () {
      final controller = QuizController();

      // Selecting an answer triggers cardTap
      controller.selectAnswer(0);
      expect(playedSfx.last, equals(SfxType.cardTap));

      // Submitting question triggers buttonTap (advances to next)
      audio.resetDebounce();
      controller.submitAnswer();
      expect(playedSfx.last, equals(SfxType.buttonTap));

      // Fast forward to last question and finish
      while (controller.currentIndex < controller.totalQuestions - 1) {
        controller.selectAnswer(0);
        audio.resetDebounce();
        controller.submitAnswer();
      }
      controller.selectAnswer(0);
      audio.resetDebounce();
      controller.submitAnswer(); // Final question submitted

      expect(controller.isCompleted, isTrue);
      expect(playedSfx.last, equals(SfxType.quizSubmit));
    });

    test('PracticeController triggers correct and incorrect SFX', () {
      final controller = PracticeController();

      // Show hint triggers hint SFX
      audio.resetDebounce();
      controller.showHint();
      expect(playedSfx.last, equals(SfxType.hint));

      // With default all-ones coefficients, equations are typically unbalanced initially
      audio.resetDebounce();
      controller.checkAnswer();
      expect(playedSfx.last, equals(SfxType.incorrect));
    });

    test(
      'ReactionMatchController triggers cardTap, correct, and incorrect',
      () {
        final controller = ReactionMatchController();

        // Tap first card -> cardTap
        audio.resetDebounce();
        controller.selectCard(0);
        expect(playedSfx.last, equals(SfxType.cardTap));

        // Tap incompatible card -> incorrect
        audio.resetDebounce();
        // Find a card that does not match card 0
        final firstCard = controller.cards[0];
        int mismatchIdx = -1;
        for (int i = 1; i < controller.cards.length; i++) {
          if (controller.cards[i].pairId != firstCard.pairId) {
            mismatchIdx = i;
            break;
          }
        }
        expect(mismatchIdx, isNot(-1));
        controller.selectCard(mismatchIdx);
        expect(playedSfx.last, equals(SfxType.incorrect));
      },
    );

    test('SessionController triggers correct and lessonComplete', () {
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(session);

      // Complete activity 1 -> correct
      audio.resetDebounce();
      controller.recordResult(key: 's1_act1', score: 10);
      expect(playedSfx.last, equals(SfxType.correct));

      // Complete activities 2 and 3
      audio.resetDebounce();
      controller.recordResult(key: 's1_act2', score: 10);
      audio.resetDebounce();
      controller.recordResult(key: 's1_act3', score: 10);

      // Complete 4th activity -> session complete! -> lessonComplete fanfare
      audio.resetDebounce();
      controller.recordResult(key: 's1_act4', score: 10);
      expect(controller.isSessionComplete, isTrue);
      expect(playedSfx.last, equals(SfxType.lessonComplete));
    });
  });
}
