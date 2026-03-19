import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/mine_provider.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        context.read<MineProvider>().updateTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MINE GLOW', style: TextStyle(letterSpacing: 2)),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.textSecondary),
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: Consumer<MineProvider>(
        builder: (context, mp, _) {
          return Column(
            children: [
              // Header UI (Timer, Smiley, Flags)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.tileEdges, width: 2),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 10),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Mine Counter
                    _buildDigitalDisplay(mp.minesRemaining),
                    
                    // Status Button (Restart)
                    GestureDetector(
                      onTap: () => mp.startGame(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.background,
                          border: Border.all(
                            color: mp.gameState == GameState.won 
                                ? AppColors.correct 
                                : mp.gameState == GameState.lost 
                                    ? AppColors.wrong 
                                    : AppColors.numberColors[1]!,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (mp.gameState == GameState.won 
                                  ? AppColors.correct 
                                  : mp.gameState == GameState.lost 
                                      ? AppColors.wrong 
                                      : AppColors.numberColors[1]!).withAlpha(80),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(
                          mp.gameState == GameState.won 
                              ? Icons.sentiment_very_satisfied
                              : mp.gameState == GameState.lost 
                                  ? Icons.sentiment_very_dissatisfied
                                  : Icons.sentiment_satisfied,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    
                    // Timer
                    _buildDigitalDisplay(mp.timeElapsed),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),

              // The Grid
              Expanded(
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  minScale: 0.5,
                  maxScale: 3.0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(mp.rows, (r) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(mp.cols, (c) {
                                  return _buildTile(context, mp, r, c);
                                }),
                              );
                            }),
                          ),
                          if (mp.gameState == GameState.won || mp.gameState == GameState.lost)
                            Container(
                              color: Colors.black.withAlpha(150),
                              child: Center(
                                child: Text(
                                  mp.gameState == GameState.won ? 'YOU WIN!' : 'GAME OVER',
                                  style: TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: mp.gameState == GameState.won ? AppColors.correct : AppColors.wrong,
                                    letterSpacing: 4,
                                    shadows: [
                                      Shadow(color: Colors.black, blurRadius: 10),
                                      Shadow(
                                        color: mp.gameState == GameState.won ? AppColors.correct : AppColors.wrong,
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDigitalDisplay(int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.numberColors[1]!.withAlpha(100)),
      ),
      child: Text(
        value.toString().padLeft(3, '0'),
        style: TextStyle(
          color: AppColors.numberColors[1],
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          shadows: [
            Shadow(color: AppColors.numberColors[1]!.withAlpha(150), blurRadius: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, MineProvider mp, int r, int c) {
    Tile tile = mp.grid[r][c];
    double size = 32.0;

    return GestureDetector(
      onTap: () => mp.revealTile(r, c),
      onLongPress: () => mp.toggleFlag(r, c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: tile.isRevealed ? AppColors.tileRevealed : AppColors.tileUnrevealed,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: AppColors.tileEdges.withAlpha(tile.isRevealed ? 50 : 255),
            width: tile.isRevealed ? 0.5 : 2,
          ),
          boxShadow: !tile.isRevealed 
            ? [BoxShadow(color: Colors.black.withAlpha(100), offset: const Offset(1, 1), blurRadius: 2)] 
            : null,
        ),
        child: Center(
          child: _buildTileContent(tile),
        ),
      ),
    );
  }

  Widget? _buildTileContent(Tile tile) {
    if (tile.isFlagged) {
      return const Icon(Icons.flag, color: AppColors.flagColor, size: 20, shadows: [Shadow(color: AppColors.flagColor, blurRadius: 10)]);
    }
    
    if (!tile.isRevealed) return null;

    if (tile.isMine) {
      return const Icon(Icons.brightness_7, color: AppColors.mineColor, size: 20, shadows: [Shadow(color: AppColors.mineColor, blurRadius: 10)]);
    }

    if (tile.neighborMines > 0) {
      Color numColor = AppColors.numberColors[tile.neighborMines] ?? Colors.white;
      return Text(
        '${tile.neighborMines}',
        style: TextStyle(
          color: numColor,
          fontWeight: FontWeight.w900,
          fontSize: 18,
          shadows: [Shadow(color: numColor.withAlpha(150), blurRadius: 10)],
        ),
      );
    }

    return null;
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AppColors.numberColors[1]!.withAlpha(100))),
        title: const Text('How to Play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
        content: const Text(
          '1. Tap a tile to reveal it.\n\n'
          '2. The numbers show how many mines are touching that tile.\n\n'
          '3. Long-press a tile to place a flag where you think a mine is hidden.\n\n'
          '4. Clear all safe tiles to win. Avoid the mines!',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('GOT IT', style: TextStyle(color: AppColors.numberColors[1], fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}
