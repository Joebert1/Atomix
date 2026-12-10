import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_radius.dart';
import '../core/constants/app_typography.dart';
import '../core/constants/app_shadows.dart';

class AtomixBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AtomixBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        boxShadow: AppShadows.softCard,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppTypography.navLabel.copyWith(
                  color: AppColors.darkBlue,
                  fontWeight: FontWeight.bold,
                );
              }
              return AppTypography.navLabel.copyWith(
                color: AppColors.textSecondary,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onTap,
            backgroundColor: AppColors.surfaceWhite,
            indicatorColor: AppColors.primaryBlue.withValues(alpha: 0.18),
            elevation: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: AppColors.textSecondary),
                selectedIcon: Icon(
                  Icons.home_rounded,
                  color: AppColors.darkBlue,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.darkBlue,
                ),
                label: 'Learn',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.edit_note_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.darkBlue,
                ),
                label: 'Practice',
              ),
              NavigationDestination(
                icon: Icon(Icons.quiz_outlined, color: AppColors.textSecondary),
                selectedIcon: Icon(
                  Icons.quiz_rounded,
                  color: AppColors.darkBlue,
                ),
                label: 'Quiz',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.smart_toy_outlined,
                  color: AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Icons.smart_toy_rounded,
                  color: AppColors.darkBlue,
                ),
                label: 'AI Helper',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
