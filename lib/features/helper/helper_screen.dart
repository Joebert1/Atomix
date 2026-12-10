import 'package:flutter/material.dart';
import '../../core/audio/audio_controller.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';
import '../../core/widgets/atomix_screen_header.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/suggested_question.dart';
import 'widgets/chat_bubble.dart';
import 'state/helper_controller.dart';
import 'data/helper_knowledge.dart';

class HelperScreen extends StatefulWidget {
  const HelperScreen({super.key});

  @override
  State<HelperScreen> createState() => _HelperScreenState();
}

class _HelperScreenState extends State<HelperScreen> {
  final HelperController _controller = HelperController();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStateChanged);
    _controller.addGreeting();
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    AudioController.instance.playSfx(SfxType.buttonTap);
    _controller.sendMessage(text);
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(showBackButton: true),
      body: AtomixBackground(
        child: Column(
          children: [
            Expanded(
              child: _controller.messages.length <= 1
                  ? _buildInitialState()
                  : _buildChatState(),
            ),

            // Hint Level Selector
            if (_controller.messages.isNotEmpty)
              Container(
                color: AppColors.surfaceWhite,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm,
                  horizontal: AppSpacing.md,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      const Text(
                        'Hint Level:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _buildHintChip(1, '1 (Basic)'),
                      const SizedBox(width: AppSpacing.sm),
                      _buildHintChip(2, '2 (Specific)'),
                      const SizedBox(width: AppSpacing.sm),
                      _buildHintChip(3, '3 (Direct)'),
                    ],
                  ),
                ),
              ),

            // Bottom Input Area
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundWhite,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: TextField(
                        controller: _textController,
                        onSubmitted: _sendMessage,
                        decoration: const InputDecoration(
                          hintText: 'Ask a question...',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      tooltip: 'Send message',
                      icon: _controller.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.surfaceWhite,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: AppColors.surfaceWhite,
                            ),
                      onPressed: _controller.isLoading
                          ? null
                          : () => _sendMessage(_textController.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintChip(int level, String label) {
    final isSelected = _controller.hintLevel == level;
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Hint Level $label',
      child: Tooltip(
        message: 'Select Hint Level $level',
        child: InkWell(
          onTap: () {
            AudioController.instance.playSfx(SfxType.buttonTap);
            _controller.setHintLevel(level);
          },
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryBlue : AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryBlue : AppColors.divider,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: AppColors.surfaceWhite,
                      ),
                      const SizedBox(width: 3),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        color: isSelected
                            ? AppColors.surfaceWhite
                            : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        80,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: kToolbarHeight + AppSpacing.md),

          // Top area
          const AtomixScreenHeader(
            title: 'AI Helper',
            subtitle: 'Ask, learn, and grow!',
          ),
          const SizedBox(height: AppSpacing.xl),

          // Greeting Card
          AtomixCard(
            color: AppColors.primaryBlue,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.smart_toy_rounded,
                  color: AppColors.surfaceWhite,
                  size: 32,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hi! What do you want to know about chemical equations?',
                        style: TextStyle(
                          color: AppColors.surfaceWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Tap a question below and I will explain it in a few lines.',
                        style: TextStyle(
                          color: AppColors.surfaceWhite,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Suggested Questions Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Suggested Questions',
                    style: TextStyle(
                      color: AppColors.darkBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '${HelperKnowledge.entries.length} topics',
                    style: const TextStyle(
                      color: AppColors.darkBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Questions List
          ...HelperKnowledge.entries.map(
            (entry) => AtomixSuggestedQuestion(
              question: entry.question,
              onTap: () => _sendMessage(entry.question),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatState() {
    return ListView.builder(
      controller: _scrollController,
      reverse: true, // Show newest messages at the bottom
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        kToolbarHeight + AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.md,
      ),
      itemCount: _controller.messages.length,
      itemBuilder: (context, index) {
        return ChatBubble(message: _controller.messages[index]);
      },
    );
  }
}
