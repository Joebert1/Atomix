import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';
import '../../widgets/atomix_mascot.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';

class PeriodicTableScreen extends StatelessWidget {
  const PeriodicTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(title: 'Periodic Table', showBackButton: true),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: kToolbarHeight + AppSpacing.md),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          '118 Elements to explore!',
                          style: AppTypography.screenTitle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const AtomixMascot(height: 60),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              AtomixCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        'Periodic Table Data Offline',
                        style: AppTypography.cardTitle,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'This is a visual placeholder. The full element database will be available soon.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
