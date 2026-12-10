import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_typography.dart';
import '../core/audio/audio_controller.dart';
import 'audio_settings_dialog.dart';

/// Compact, WCAG AAA-compliant application header with dark navy background,
/// crisp typography, and Android status-bar safe-area protection.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? subtitle;
  final bool showLogo;
  final bool showBackButton;
  final List<Widget>? actions;
  final bool showAudioSettings;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isTransparent;
  final PreferredSizeWidget? bottom;

  const AppHeader({
    super.key,
    this.title,
    this.subtitle,
    this.showLogo = false,
    this.showBackButton = true,
    this.actions,
    this.showAudioSettings = false,
    this.backgroundColor,
    this.foregroundColor,
    this.isTransparent = false,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = isTransparent
        ? Colors.transparent
        : (backgroundColor ??
              (title != null ? AppColors.headerNavy : Colors.transparent));

    final effectiveFg =
        foregroundColor ??
        (effectiveBg == Colors.transparent
            ? AppColors.textPrimary
            : Colors.white);

    final effectiveActions =
        actions ??
        (showAudioSettings
            ? [
                IconButton(
                  icon: Icon(Icons.tune_rounded, color: effectiveFg),
                  tooltip: 'Audio Settings',
                  onPressed: () {
                    AudioController.instance.playSfx(SfxType.buttonTap);
                    showAudioSettingsDialog(context);
                  },
                ),
              ]
            : null);

    return AppBar(
      backgroundColor: effectiveBg,
      elevation: effectiveBg == Colors.transparent ? 0 : 3,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      centerTitle: true,
      leading: showBackButton && Navigator.canPop(context)
          ? IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: effectiveFg),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: showLogo
          ? Image.asset('assets/images/atomix_logo.png', height: 40)
          : (title != null
                ? (subtitle == null
                      ? Text(
                          title!,
                          style: AppTypography.screenTitle.copyWith(
                            color: effectiveFg,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title!,
                              style: AppTypography.screenTitle.copyWith(
                                color: effectiveFg,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: AppTypography.caption.copyWith(
                                color: effectiveFg.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ))
                : null),
      actions: effectiveActions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight +
        (subtitle != null ? 16 : 0) +
        (bottom?.preferredSize.height ?? 0),
  );
}
