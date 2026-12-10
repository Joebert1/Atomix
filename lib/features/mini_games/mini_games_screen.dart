import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../../app/routes.dart';
import '../home/widgets/module_card.dart';
import 'screens/count_atoms_screen.dart';
import 'screens/coefficient_challenge_screen.dart';
import 'screens/reaction_match_screen.dart';
import 'screens/fix_equation_screen.dart';

class MiniGamesScreen extends StatelessWidget {
  const MiniGamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: const AppHeader(
        title: 'Mini Games',
        subtitle: '5 Interactive Chemistry Games',
        showBackButton: true,
      ),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  // Sized from the label budget so "Balance the Scale" and
                  // "Coefficient Challenge" are never clipped on a phone.
                  mainAxisExtent: AtomixModuleCard.tileExtent(context),
                ),
                children: [
                  AtomixModuleCard(
                    title: 'Balance the Scale',
                    subtitle: '40 challenges',
                    icon: Icons.balance_rounded,
                    iconColor: AppColors.accentYellow,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.balanceGame),
                  ),
                  AtomixModuleCard(
                    title: 'Count the Atoms',
                    subtitle: 'Learn to count',
                    icon: Icons.calculate_rounded,
                    iconColor: AppColors.primaryBlue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CountAtomsScreen(),
                      ),
                    ),
                  ),
                  AtomixModuleCard(
                    title: 'Coefficient Challenge',
                    subtitle: 'Find the numbers',
                    icon: Icons.numbers_rounded,
                    iconColor: AppColors.secondaryBlue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CoefficientChallengeScreen(),
                      ),
                    ),
                  ),
                  AtomixModuleCard(
                    title: 'Reaction Match',
                    subtitle: 'Match equations',
                    icon: Icons.style_rounded,
                    iconColor: AppColors.success,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReactionMatchScreen(),
                      ),
                    ),
                  ),
                  AtomixModuleCard(
                    title: 'Fix the Equation',
                    subtitle: 'Spot the errors',
                    icon: Icons.build_rounded,
                    iconColor: AppColors.accentRed,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FixEquationScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
