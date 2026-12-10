import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

enum SfxType {
  buttonTap,
  cardTap,
  coefficientIncrease,
  coefficientDecrease,
  scaleMove,
  hint,
  correct,
  incorrect,
  quizSubmit,
  lessonComplete,
  gameComplete,
  elementSelect,
  navigation,
}

class AudioController extends ChangeNotifier with WidgetsBindingObserver {
  static final AudioController instance = AudioController._internal();
  AudioController._internal();

  bool get _isTest {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  late SharedPreferences _prefs;

  bool _soundOn = true;
  bool _musicOn = true;
  bool _narrationOn = true;

  bool get soundOn => _soundOn;
  bool get musicOn => _musicOn;
  bool get narrationOn => _narrationOn;

  AudioPlayer? _musicPlayer;
  AudioPlayer? _sfxPlayer;
  AudioPlayer? _feedbackPlayer;
  bool _observerRegistered = false;

  // Rate-limiting / debounce tracker to prevent overlapping repeated sounds
  final Map<SfxType, DateTime> _lastPlayedTime = {};
  static const Duration _minSfxInterval = Duration(milliseconds: 60);

  // Test observation hooks
  @visibleForTesting
  void Function(SfxType type)? onSfxPlayedForTest;

  @visibleForTesting
  void Function(String path)? onMusicPlayedForTest;

  @visibleForTesting
  void initForTesting(SharedPreferences prefs) {
    _prefs = prefs;
    _soundOn = _prefs.getBool('soundOn') ?? true;
    _musicOn = _prefs.getBool('musicOn') ?? true;
    _narrationOn = _prefs.getBool('narrationOn') ?? true;
    resetDebounce();
  }

  @visibleForTesting
  void resetDebounce() {
    _lastPlayedTime.clear();
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _soundOn = _prefs.getBool('soundOn') ?? true;
    _musicOn = _prefs.getBool('musicOn') ?? true;
    _narrationOn = _prefs.getBool('narrationOn') ?? true;

    try {
      if (!_isTest) {
        try {
          await AudioPlayer.global.setAudioContext(
            AudioContext(
              android: const AudioContextAndroid(
                isSpeakerphoneOn: false,
                stayAwake: false,
                contentType: AndroidContentType.music,
                usageType: AndroidUsageType.media,
                audioFocus: AndroidAudioFocus.none,
                audioMode: AndroidAudioMode.normal,
              ),
              iOS: AudioContextIOS(
                category: AVAudioSessionCategory.ambient,
                options: const {AVAudioSessionOptions.mixWithOthers},
              ),
            ),
          );
          debugPrint(
            '[AudioController] Global AudioContext initialized with mixWithOthers / audioFocus: none',
          );
        } catch (e) {
          debugPrint(
            '[AudioController] Notice: Global AudioContext setup deferred: $e',
          );
        }

        if (!_observerRegistered) {
          WidgetsBinding.instance.addObserver(this);
          _observerRegistered = true;
        }

        _musicPlayer = AudioPlayer(playerId: 'atomix_bgm');
        await _musicPlayer?.setReleaseMode(ReleaseMode.loop);
        await _musicPlayer?.setVolume(0.35);

        _sfxPlayer = AudioPlayer(playerId: 'atomix_sfx');
        _feedbackPlayer = AudioPlayer(playerId: 'atomix_feedback');
        debugPrint(
          '[AudioController] Dedicated BGM, SFX, and Feedback players initialized',
        );
      }

      if (_musicOn) {
        await playMusic();
      }
    } catch (e) {
      debugPrint('[AudioController] Audio initialization error: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      debugPrint(
        '[AudioController] Lifecycle transition ($state): Pausing background music',
      );
      _musicPlayer?.pause();
    } else if (state == AppLifecycleState.resumed) {
      debugPrint(
        '[AudioController] Lifecycle transition (resumed): musicOn=$_musicOn',
      );
      if (_musicOn) {
        if (_musicPlayer?.state == PlayerState.paused) {
          _musicPlayer?.resume();
        } else if (_musicPlayer?.state != PlayerState.playing) {
          playMusic();
        }
      }
    }
  }

  void setSound(bool value) {
    if (_soundOn == value) return;
    _soundOn = value;
    _prefs.setBool('soundOn', _soundOn);
    notifyListeners();
  }

  void toggleSound() => setSound(!_soundOn);

  void setMusic(bool value) {
    if (_musicOn == value) return;
    _musicOn = value;
    _prefs.setBool('musicOn', _musicOn);

    if (_musicOn) {
      playMusic();
    } else {
      _musicPlayer?.stop();
    }
    notifyListeners();
  }

  void toggleMusic() => setMusic(!_musicOn);

  void setNarration(bool value) {
    if (_narrationOn == value) return;
    _narrationOn = value;
    _prefs.setBool('narrationOn', _narrationOn);
    notifyListeners();
  }

  void toggleNarration() => setNarration(!_narrationOn);

  Future<void> playMusic() async {
    if (!_musicOn) return;
    if (_isTest) {
      onMusicPlayedForTest?.call('audio/music_background.mp3');
      return;
    }
    try {
      _musicPlayer ??= AudioPlayer(playerId: 'atomix_bgm');
      await _musicPlayer?.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer?.setVolume(0.35);
      await _musicPlayer?.play(AssetSource('audio/music_background.mp3'));
      debugPrint(
        '[AudioController] BGM playback started (audio/music_background.mp3, volume 0.35, loop)',
      );
    } catch (e) {
      debugPrint('[AudioController] Error playing music: $e');
    }
  }

  /// Plays a safe sound effect preview (always audible regardless of current soundOn toggle)
  /// so the user can test their device volume.
  Future<void> previewSfx() async {
    if (_isTest) {
      onSfxPlayedForTest?.call(SfxType.correct);
      return;
    }
    final path = assetPathForSfx(SfxType.correct);
    try {
      final player = _feedbackPlayer ??= AudioPlayer(
        playerId: 'atomix_feedback',
      );
      await player.stop();
      await player.play(AssetSource(path));
      debugPrint('[AudioController] Preview sound played ($path)');
    } catch (e) {
      debugPrint('[AudioController] Error playing preview SFX $path: $e');
    }
  }

  /// Maps an [SfxType] to its bundled asset path.
  static String assetPathForSfx(SfxType type) {
    switch (type) {
      case SfxType.buttonTap:
        return 'audio/sfx_button_tap.mp3';
      case SfxType.cardTap:
        return 'audio/sfx_card_tap.mp3';
      case SfxType.coefficientIncrease:
        return 'audio/sfx_coeff_inc.mp3';
      case SfxType.coefficientDecrease:
        return 'audio/sfx_coeff_dec.mp3';
      case SfxType.scaleMove:
        return 'audio/sfx_scale_move.mp3';
      case SfxType.hint:
        return 'audio/sfx_hint.mp3';
      case SfxType.correct:
        return 'audio/sfx_correct.mp3';
      case SfxType.incorrect:
        return 'audio/sfx_incorrect.mp3';
      case SfxType.quizSubmit:
        return 'audio/sfx_quiz_submit.mp3';
      case SfxType.lessonComplete:
        return 'audio/sfx_lesson_complete.mp3';
      case SfxType.gameComplete:
        return 'audio/sfx_game_complete.mp3';
      case SfxType.elementSelect:
        return 'audio/sfx_element_select.mp3';
      case SfxType.navigation:
        return 'audio/sfx_navigation.mp3';
    }
  }

  Future<void> playSfx(SfxType type) async {
    if (!_soundOn) return;

    // Debounce rapid repeated taps of the identical sound type
    final now = DateTime.now();
    final last = _lastPlayedTime[type];
    if (last != null && now.difference(last) < _minSfxInterval) {
      return;
    }
    _lastPlayedTime[type] = now;

    if (_isTest) {
      onSfxPlayedForTest?.call(type);
      return;
    }

    final path = assetPathForSfx(type);
    try {
      final isFeedback =
          type == SfxType.correct ||
          type == SfxType.incorrect ||
          type == SfxType.quizSubmit ||
          type == SfxType.lessonComplete ||
          type == SfxType.gameComplete;

      final targetPlayer = isFeedback
          ? (_feedbackPlayer ??= AudioPlayer(playerId: 'atomix_feedback'))
          : (_sfxPlayer ??= AudioPlayer(playerId: 'atomix_sfx'));

      await targetPlayer.stop();
      await targetPlayer.play(AssetSource(path));
      debugPrint('[AudioController] Played SFX $type ($path)');
    } catch (e) {
      debugPrint('[AudioController] Error playing SFX $path: $e');
    }
  }

  Future<void> disposeController() async {
    try {
      if (_observerRegistered) {
        WidgetsBinding.instance.removeObserver(this);
        _observerRegistered = false;
      }
      await _musicPlayer?.stop();
      await _musicPlayer?.dispose();
      _musicPlayer = null;

      await _sfxPlayer?.stop();
      await _sfxPlayer?.dispose();
      _sfxPlayer = null;

      await _feedbackPlayer?.stop();
      await _feedbackPlayer?.dispose();
      _feedbackPlayer = null;
      debugPrint('[AudioController] Disposed all audio players cleanly');
    } catch (e) {
      debugPrint('[AudioController] Error disposing audio players: $e');
    }
  }
}
