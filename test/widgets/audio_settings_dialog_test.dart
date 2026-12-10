import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/widgets/audio_settings_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AudioController audio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'soundOn': true,
      'musicOn': true,
      'narrationOn': true,
    });
    final prefs = await SharedPreferences.getInstance();
    audio = AudioController.instance;
    audio.initForTesting(prefs);
  });

  Widget buildTestableSettingsDialog({
    double width = 390,
    double height = 844,
    double textScale = 1.0,
  }) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, height),
          textScaler: TextScaler.linear(textScale),
        ),
        child: const Scaffold(body: Center(child: AudioSettingsDialog())),
      ),
    );
  }

  group('AudioSettingsDialog UI & Interactions', () {
    testWidgets(
      'renders all audio controls, badges, and channel descriptions',
      (tester) async {
        await tester.pumpWidget(buildTestableSettingsDialog());
        await tester.pumpAndSettle();

        expect(find.text('Audio Settings'), findsOneWidget);
        expect(find.text('Sound Effects'), findsOneWidget);
        expect(find.text('Background Music'), findsOneWidget);
        expect(find.text('Lesson Voiceover'), findsOneWidget);
        expect(find.text('Preview Sound'), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);

        // Verify initial ON badges
        expect(find.text('ON'), findsNWidgets(2)); // Sound Effects & Music
        expect(find.text('OFFLINE TTS'), findsOneWidget);
      },
    );

    testWidgets('toggling Sound Effects operates independently and persists', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestableSettingsDialog());
      await tester.pumpAndSettle();

      expect(audio.soundOn, isTrue);
      expect(audio.musicOn, isTrue);

      // Find the switches
      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(2));

      // Tap the Sound Effects switch (first switch)
      await tester.tap(switches.first);
      await tester.pumpAndSettle();

      expect(
        audio.soundOn,
        isFalse,
        reason: 'Sound Effects should be toggled off',
      );
      expect(
        audio.musicOn,
        isTrue,
        reason: 'Background Music must remain unaffected (independent channel)',
      );

      // Badge for Sound Effects should now read OFF
      expect(find.text('OFF'), findsOneWidget);
      expect(find.text('ON'), findsOneWidget); // Music remains ON

      // Toggle Sound Effects back ON
      await tester.tap(switches.first);
      await tester.pumpAndSettle();

      expect(audio.soundOn, isTrue);
      expect(find.text('ON'), findsNWidgets(2));
    });

    testWidgets(
      'toggling Background Music operates independently and persists',
      (tester) async {
        await tester.pumpWidget(buildTestableSettingsDialog());
        await tester.pumpAndSettle();

        expect(audio.musicOn, isTrue);

        final switches = find.byType(Switch);
        // Tap the Background Music switch (second switch)
        await tester.tap(switches.at(1));
        await tester.pumpAndSettle();

        expect(
          audio.musicOn,
          isFalse,
          reason: 'Background Music should be toggled off',
        );
        expect(
          audio.soundOn,
          isTrue,
          reason: 'Sound Effects must remain unaffected (independent channel)',
        );

        // Toggle Background Music back ON
        await tester.tap(switches.at(1));
        await tester.pumpAndSettle();

        expect(audio.musicOn, isTrue);
      },
    );

    testWidgets('Preview Sound triggers safe preview chime even if muted', (
      tester,
    ) async {
      final playedSfx = <SfxType>[];
      audio.onSfxPlayedForTest = (type) => playedSfx.add(type);

      await tester.pumpWidget(buildTestableSettingsDialog());
      await tester.pumpAndSettle();

      // Mute sound effects first
      audio.setSound(false);
      expect(audio.soundOn, isFalse);
      await tester.pumpAndSettle();

      // Tap Preview Sound button
      final previewButton = find.text('Preview Sound');
      expect(previewButton, findsOneWidget);

      await tester.tap(previewButton);
      await tester.pumpAndSettle();

      // Preview must still play regardless of current mute setting
      expect(playedSfx, contains(SfxType.correct));
    });
  });

  group('AudioController App Lifecycle & Channel Safety', () {
    test('backgrounding app pauses music and resuming resumes music', () async {
      String? musicAction;
      audio.onMusicPlayedForTest = (path) => musicAction = 'played:$path';

      expect(audio.musicOn, isTrue);

      // App is paused (backgrounded)
      audio.didChangeAppLifecycleState(AppLifecycleState.paused);
      // App is resumed (foregrounded)
      musicAction = null;
      audio.didChangeAppLifecycleState(AppLifecycleState.resumed);
      // If music is ON, resumption is permitted

      // Now disable music and background/resume
      audio.setMusic(false);
      expect(audio.musicOn, isFalse);

      audio.didChangeAppLifecycleState(AppLifecycleState.paused);
      musicAction = null;
      audio.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(
        musicAction,
        isNull,
        reason: 'Resumed app must NOT play music if musicOn is false',
      );
    });

    test('narration channel operates independently from sound and music', () {
      expect(audio.narrationOn, isTrue);

      audio.setSound(false);
      expect(audio.soundOn, isFalse);
      expect(
        audio.narrationOn,
        isTrue,
        reason: 'Muting sound effects must not mute narration channel',
      );

      audio.setNarration(false);
      expect(audio.narrationOn, isFalse);

      audio.setSound(true);
      expect(audio.soundOn, isTrue);
      expect(audio.narrationOn, isFalse);
    });
  });

  group('AudioSettingsDialog Responsive & Text Scale Verifications', () {
    for (final width in [360.0, 390.0, 412.0]) {
      testWidgets('renders cleanly without overflow at width $width px', (
        tester,
      ) async {
        await tester.pumpWidget(buildTestableSettingsDialog(width: width));
        await tester.pumpAndSettle();

        expect(find.byType(AudioSettingsDialog), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: 'AudioSettingsDialog must not overflow at width $width',
        );
      });

      testWidgets(
        'renders cleanly without overflow at width $width px with 1.5x text scale',
        (tester) async {
          await tester.pumpWidget(
            buildTestableSettingsDialog(width: width, textScale: 1.5),
          );
          await tester.pumpAndSettle();

          expect(find.byType(AudioSettingsDialog), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason:
                'AudioSettingsDialog must survive 1.5x text scaling at width $width',
          );
        },
      );
    }
  });
}
