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
                builder: (context) => _buildHowToPlayDialog(context),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () {
              context.read<GameProvider>().restartGame();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Consumer<GameProvider>(
          builder: (context, gameProvider, child) {
            return Column(
              children: [
                const SizedBox(height: 10),
                _buildHeader(context, gameProvider),
                const SizedBox(height: 30),
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onVerticalDragEnd: (details) {
                        if (details.velocity.pixelsPerSecond.dy < 0) {
                          gameProvider.handleSwipe(SwipeDirection.up);
                        } else if (details.velocity.pixelsPerSecond.dy > 0) {
                          gameProvider.handleSwipe(SwipeDirection.down);
                        }
                      },
                      onHorizontalDragEnd: (details) {
                        if (details.velocity.pixelsPerSecond.dx < 0) {
                          gameProvider.handleSwipe(SwipeDirection.left);
                        } else if (details.velocity.pixelsPerSecond.dx > 0) {
                          gameProvider.handleSwipe(SwipeDirection.right);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8.0),
                        margin: const EdgeInsets.symmetric(horizontal: 16.0),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withAlpha(20),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: AspectRatio(
                          aspectRatio: 1.0,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Stack(
                                children: _buildGridElements(
                                  context,
                                  gameProvider,
                                  constraints.maxWidth,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (gameProvider.isGameOver)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40.0),
                    child: Column(
                      children: [
                        Text(
                          'Game Over!',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(color: AppColors.accent, fontSize: 32),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => gameProvider.restartGame(),
                          child: const Text('PLAY AGAIN'),
                        ),
                      ],
                    ),
                  ),
                if (!gameProvider.isGameOver)
                  const SizedBox(height: 100), // Spacing when no button
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, GameProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildScoreBox(context, 'SCORE', provider.score, AppColors.primary),
        _buildScoreBox(context, 'BEST', provider.highScore, AppColors.accent),
      ],
    );
  }

  Widget _buildScoreBox(
    BuildContext context,
    String label,
    int score,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(100), width: 1),
        boxShadow: [BoxShadow(color: color.withAlpha(30), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 14,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$score',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: color, fontSize: 28),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGridElements(
    BuildContext context,
    GameProvider provider,
    double maxWidth,
  ) {
    List<Widget> gridItems = [];
    const int size = GameProvider.gridSize;
    final double cellSize = (maxWidth - (size + 1) * 8) / size;

    // Draw background cells
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        gridItems.add(
          Positioned(
            left: 8 + c * (cellSize + 8),
            top: 8 + r * (cellSize + 8),
            width: cellSize,
            height: cellSize,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.emptyCell,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        );
      }
    }

    // Draw active tiles
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final val = provider.grid[r][c];
        if (val != 0) {
          final bgColor = AppColors.getTileColor(val);
          final textColor = AppColors.getTileTextColor(val);

          gridItems.add(
            AnimatedPositioned(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutQuad,
              left: 8 + c * (cellSize + 8),
              top: 8 + r * (cellSize + 8),
              width: cellSize,
              height: cellSize,
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: bgColor.withAlpha(150), width: 2),
                  boxShadow: [
                    if (val >= 16)
                      BoxShadow(
                        color: bgColor.withAlpha(100),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$val',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: textColor,
                      fontSize: val > 512 ? 24 : 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      }
    }

    return gridItems;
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
            _buildRuleRow(
              context,
              Icons.swipe,
              'Swipe to Move',
              'Swipe up, down, left, or right to move all tiles in that direction.',
            ),
            const SizedBox(height: 16),
            _buildRuleRow(
              context,
              Icons.merge_type,
              'Merge Tiles',
              'When two tiles with the same number touch, they merge into one! (e.g., 2 + 2 = 4)',
            ),
            const SizedBox(height: 16),
            _buildRuleRow(
              context,
              Icons.emoji_events,
              'Win the Game',
              'Keep combining tiles until you create a tile with the number 2048 to win!',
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

  Widget _buildRuleRow(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
