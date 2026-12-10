import 'package:flutter/material.dart';
import '../core/audio/audio_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_typography.dart';

/// Accessible modal dialog providing students with independent controls for
/// Sound Effects, Background Music, and future Lesson Narration.
class AudioSettingsDialog extends StatelessWidget {
  const AudioSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceWhite,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ListenableBuilder(
            listenable: AudioController.instance,
            builder: (context, _) {
              final audio = AudioController.instance;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Dialog Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: AppColors.darkBlue,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Audio Settings',
                          style: AppTypography.screenTitle.copyWith(
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.textSecondary,
                        tooltip: 'Close Audio Settings',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Configure audio playback preferences. Changes take effect immediately and are saved offline.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(color: AppColors.divider, height: 1),
                  const SizedBox(height: AppSpacing.md),

                  // Section 1: Sound Effects Channel
                  _AudioControlCard(
                    icon: audio.soundOn
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    title: 'Sound Effects',
                    description:
                        'Tactile button taps, chemical bond snaps, and educational correct/incorrect feedback chimes.',
                    isOn: audio.soundOn,
                    onChanged: (val) {
                      audio.setSound(val);
                      if (val) {
                        audio.playSfx(SfxType.buttonTap);
                      }
                    },
                    extraAction: OutlinedButton.icon(
                      onPressed: () => audio.previewSfx(),
                      icon: const Icon(
                        Icons.play_circle_outline_rounded,
                        size: 18,
                      ),
                      label: const Text(
                        'Preview Sound',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryBlue,
                        side: BorderSide(
                          color: AppColors.primaryBlue.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Section 2: Background Music Channel
                  _AudioControlCard(
                    icon: audio.musicOn
                        ? Icons.music_note_rounded
                        : Icons.music_off_rounded,
                    title: 'Background Music',
                    description:
                        'Calm ambient synthesizer music loop designed for focused reading and laboratory study.',
                    isOn: audio.musicOn,
                    onChanged: (val) {
                      audio.setMusic(val);
                      if (audio.soundOn) {
                        audio.playSfx(SfxType.buttonTap);
                      }
                    },
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Section 3: Spoken Lesson Explanations (Architectural Channel Separation)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.divider.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.record_voice_over_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            const Expanded(
                              child: Text(
                                'Lesson Voiceover',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            _StatusBadge(
                              text: 'OFFLINE TTS',
                              backgroundColor: const Color(0xFFFFF3E0),
                              textColor: const Color(0xFFE65100),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'Spoken audio explanations (PDF Page 14) operate as an independent channel from sound effects. Requires on-device offline voice support.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Close Action
                  ElevatedButton(
                    onPressed: () {
                      if (audio.soundOn) {
                        audio.playSfx(SfxType.buttonTap);
                      }
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.surfaceWhite,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AudioControlCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isOn;
  final ValueChanged<bool> onChanged;
  final Widget? extraAction;

  const _AudioControlCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.isOn,
    required this.onChanged,
    this.extraAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOn
              ? AppColors.primaryBlue.withValues(alpha: 0.3)
              : AppColors.divider,
          width: isOn ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: isOn ? AppColors.darkBlue : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _StatusBadge(
                text: isOn ? 'ON' : 'OFF',
                backgroundColor: isOn
                    ? AppColors.productBg
                    : const Color(0xFFECEFF1),
                textColor: isOn
                    ? AppColors.successDark
                    : AppColors.disabledButtonFg,
              ),
              const SizedBox(width: AppSpacing.xs),
              Semantics(
                label: '$title toggle',
                value: isOn ? 'Enabled' : 'Disabled',
                child: Switch(
                  value: isOn,
                  onChanged: onChanged,
                  activeThumbColor: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          if (extraAction != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(alignment: Alignment.centerLeft, child: extraAction!),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;

  const _StatusBadge({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Helper function to display the [AudioSettingsDialog].
Future<void> showAudioSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const AudioSettingsDialog(),
  );
}
