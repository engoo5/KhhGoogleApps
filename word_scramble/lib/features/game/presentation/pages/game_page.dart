import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/game_provider.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.accent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => _buildHowToPlayDialog(ctx),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () => context.read<GameProvider>().restartGame(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Consumer<GameProvider>(
          builder: (context, gp, child) {
            return Column(
              children: [
                const SizedBox(height: 10),
                _buildScoreBar(context, gp),
                const SizedBox(height: 24),
                // Hint area
                if (gp.showHint)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.hint.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.hint.withAlpha(100),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lightbulb,
                            color: AppColors.hint,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            gp.hintText,
                            style: const TextStyle(
                              color: AppColors.hint,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Spacer(),
                // Answer slots
                _buildAnswerSlots(context, gp),
                const SizedBox(height: 10),
                // Feedback
                if (gp.isCorrect)
                  const Text(
                    'Correct!',
                    style: TextStyle(
                      color: AppColors.correct,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (gp.isWrong)
                  const Text(
                    'Try Again!',
                    style: TextStyle(
                      color: AppColors.wrong,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 30),
                // Scrambled letter tiles
                _buildLetterTiles(context, gp),
                const SizedBox(height: 24),
                // Action buttons
                _buildActionButtons(context, gp),
                const Spacer(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildScoreBar(BuildContext context, GameProvider gp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildScoreBox(context, 'SCORE', gp.score, AppColors.primary),
          _buildStreakBox(context, gp.streak),
          _buildScoreBox(context, 'BEST', gp.highScore, AppColors.accent),
        ],
      ),
    );
  }

  Widget _buildScoreBox(
    BuildContext context,
    String label,
    int value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
        boxShadow: [BoxShadow(color: color.withAlpha(20), blurRadius: 8)],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakBox(BuildContext context, int streak) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hint.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department,
            color: AppColors.hint,
            size: 20,
          ),
          const SizedBox(width: 4),
          Text(
            '$streak',
            style: const TextStyle(
              color: AppColors.hint,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerSlots(BuildContext context, GameProvider gp) {
    final wordLength = gp.currentWord.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(wordLength, (index) {
          final hasLetter = index < gp.userAnswer.length;
          final letter = hasLetter ? gp.userAnswer[index] : '';
          Color borderColor = AppColors.primary.withAlpha(100);
          if (gp.isCorrect) borderColor = AppColors.correct;
          if (gp.isWrong) borderColor = AppColors.wrong;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 50,
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: hasLetter ? AppColors.surface : AppColors.emptyCell,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: hasLetter
                  ? [BoxShadow(color: borderColor.withAlpha(40), blurRadius: 8)]
                  : [],
            ),
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  color: gp.isCorrect ? AppColors.correct : Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLetterTiles(BuildContext context, GameProvider gp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: List.generate(gp.scrambledLetters.length, (index) {
          final isSelected = gp.selectedIndices.contains(index);
          return GestureDetector(
            onTap: isSelected ? null : () => gp.selectLetter(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.letterTilePlaced.withAlpha(40)
                    : AppColors.letterTile,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.letterTilePlaced.withAlpha(100)
                      : AppColors.primary.withAlpha(60),
                  width: 2,
                ),
                boxShadow: isSelected
                    ? []
                    : [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(30),
                          blurRadius: 8,
                        ),
                      ],
              ),
              child: Center(
                child: Text(
                  gp.scrambledLetters[index],
                  style: TextStyle(
                    color: isSelected ? AppColors.textSecondary : Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, GameProvider gp) {
    if (gp.isCorrect) {
      return ElevatedButton(
        onPressed: () => gp.nextRound(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text(
          'NEXT WORD',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Clear
        IconButton(
          onPressed: gp.userAnswer.isEmpty ? null : () => gp.clearAnswer(),
          icon: Icon(
            Icons.clear_all,
            color: gp.userAnswer.isEmpty
                ? AppColors.textSecondary
                : AppColors.wrong,
            size: 32,
          ),
          tooltip: 'Clear',
        ),
        const SizedBox(width: 16),
        // Backspace
        IconButton(
          onPressed: gp.userAnswer.isEmpty ? null : () => gp.removeLetter(),
          icon: Icon(
            Icons.backspace_outlined,
            color: gp.userAnswer.isEmpty
                ? AppColors.textSecondary
                : Colors.white,
            size: 28,
          ),
          tooltip: 'Backspace',
        ),
        const SizedBox(width: 16),
        // Hint
        IconButton(
          onPressed: gp.hintsRemaining > 0 ? () => gp.useHint() : null,
          icon: Badge(
            label: Text(
              '${gp.hintsRemaining}',
              style: const TextStyle(fontSize: 10),
            ),
            child: Icon(
              Icons.lightbulb_outline,
              color: gp.hintsRemaining > 0
                  ? AppColors.hint
                  : AppColors.textSecondary,
              size: 28,
            ),
          ),
          tooltip: 'Hint',
        ),
        const SizedBox(width: 16),
        // Skip
        IconButton(
          onPressed: () => gp.skipWord(),
          icon: const Icon(
            Icons.skip_next,
            color: AppColors.textSecondary,
            size: 32,
          ),
          tooltip: 'Skip',
        ),
      ],
    );
  }

  Widget _buildHowToPlayDialog(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.primary, width: 2),
      ),
      title: Text(
        'How to Play',
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ruleRow(
              context,
              Icons.touch_app,
              'Tap Letters',
              'Tap scrambled letters to spell out the hidden word.',
            ),
            const SizedBox(height: 16),
            _ruleRow(
              context,
              Icons.lightbulb,
              'Use Hints',
              'Stuck? Use a hint to reveal the next correct letter. You get 3 per game.',
            ),
            const SizedBox(height: 16),
            _ruleRow(
              context,
              Icons.local_fire_department,
              'Build Streaks',
              'Solve words in a row to build streaks and earn bonus points!',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'GOT IT',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _ruleRow(
    BuildContext context,
    IconData icon,
    String title,
    String desc,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
