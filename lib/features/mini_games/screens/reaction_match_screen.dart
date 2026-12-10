import 'package:flutter/material.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/atomix_background.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_colors.dart';
import '../state/reaction_match_controller.dart';

class ReactionMatchScreen extends StatefulWidget {
  const ReactionMatchScreen({super.key});

  @override
  State<ReactionMatchScreen> createState() => _ReactionMatchScreenState();
}

class _ReactionMatchScreenState extends State<ReactionMatchScreen> {
  late ReactionMatchController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ReactionMatchController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: const AppHeader(title: 'Reaction Match', showBackButton: true),
      body: AtomixBackground(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Matches: ${_controller.matchedPairIds.length}/4',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.darkBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Score: ${_controller.score}',
                      style: const TextStyle(
                        color: AppColors.darkBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'Match Reactants with Products',
                  style: TextStyle(
                    color: AppColors.textNavy,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Grid
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: _controller.cards.length,
                  itemBuilder: (context, index) {
                    final card = _controller.cards[index];
                    final isMatched = _controller.matchedPairIds.contains(
                      card.pairId,
                    );
                    final isSelected = _controller.firstSelectedIdx == index;

                    if (isMatched) {
                      return const SizedBox.shrink(); // Hide matched cards
                    }

                    return Semantics(
                      button: true,
                      selected: isSelected,
                      label: 'Reaction card: ${card.text}',
                      child: AtomixCard(
                        onTap: () => _controller.selectCard(index),
                        color: isSelected
                            ? AppColors.darkBlue
                            : AppColors.surfaceWhite,
                        borderColor: isSelected
                            ? AppColors.secondaryBlue
                            : null,
                        child: Stack(
                          children: [
                            if (isSelected)
                              const Positioned(
                                top: 0,
                                right: 0,
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.secondaryBlue,
                                  size: 16,
                                ),
                              ),
                            Center(
                              child: Text(
                                card.text,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? AppColors.surfaceWhite
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (_controller.isCompleted) ...[
                const SizedBox(height: AppSpacing.xl),
                AtomixCard(
                  color: AppColors.success,
                  child: Column(
                    children: [
                      const Text(
                        'Level Complete!',
                        style: TextStyle(
                          color: AppColors.surfaceWhite,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Final Score: ${_controller.score}',
                        style: const TextStyle(
                          color: AppColors.surfaceWhite,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                ElevatedButton(
                  onPressed: _controller.resetGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceWhite,
                    foregroundColor: AppColors.darkBlue,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Play Again',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
