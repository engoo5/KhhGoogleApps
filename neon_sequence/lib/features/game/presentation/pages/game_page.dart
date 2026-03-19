import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/sequence_provider.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  @override
  void initState() {
    super.initState();
    // Start the game automatically when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SequenceProvider>().startGame();
    });
  }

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
            icon: const Icon(Icons.help_outline, color: AppColors.textSecondary),
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: Consumer<SequenceProvider>(
        builder: (context, sp, child) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Score Display
              Text(
                'SCORE: ${sp.score}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(color: AppColors.padBlue.withAlpha(100), blurRadius: 15),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'BEST: ${sp.highScore}',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 40),

              // Status Message
              SizedBox(
                height: 30,
                child: Text(
                  sp.isGameOver
                      ? 'GAME OVER'
                      : sp.isPlayingSequence
                          ? 'WATCH...'
                          : 'YOUR TURN',
                  style: TextStyle(
                    color: sp.isGameOver 
                        ? AppColors.wrong 
                        : sp.isPlayingSequence 
                            ? AppColors.padAmber 
                            : AppColors.correct,
                    fontSize: 20,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: (sp.isGameOver 
                            ? AppColors.wrong 
                            : sp.isPlayingSequence 
                                ? AppColors.padAmber 
                                : AppColors.correct).withAlpha(100),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Game Grid
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(child: _buildPad(context, NeonPad.blue, AppColors.padBlue, sp)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildPad(context, NeonPad.pink, AppColors.padPink, sp)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(child: _buildPad(context, NeonPad.green, AppColors.padGreen, sp)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildPad(context, NeonPad.amber, AppColors.padAmber, sp)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // Retry button
              AnimatedOpacity(
                opacity: sp.isGameOver ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: ElevatedButton.icon(
                  onPressed: sp.isGameOver ? () => sp.startGame() : null,
                  icon: const Icon(Icons.refresh, color: Colors.black),
                  label: const Text(
                    'PLAY AGAIN',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 2),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPad(BuildContext context, NeonPad pad, Color baseColor, SequenceProvider sp) {
    final isLit = sp.activePad == pad;
    
    return GestureDetector(
      onPanDown: (_) {
        if (!sp.isPlayingSequence && !sp.isGameOver) {
          sp.onPadTapped(pad);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        decoration: BoxDecoration(
          color: isLit ? baseColor : baseColor.withAlpha(30),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isLit ? Colors.white : baseColor.withAlpha(150),
            width: isLit ? 4 : 2,
          ),
          boxShadow: isLit
              ? [
                  BoxShadow(color: baseColor.withAlpha(150), blurRadius: 40, spreadRadius: 10),
                  BoxShadow(color: Colors.white.withAlpha(150), blurRadius: 10),
                ]
              : [
                  BoxShadow(color: baseColor.withAlpha(20), blurRadius: 15, spreadRadius: 2),
                ],
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AppColors.padBlue.withAlpha(100))),
        title: const Text('How to Play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
        content: const Text(
          '1. Watch the sequence of glowing lights carefully.\n\n'
          '2. Repeat the pattern by tapping the pads in the exact same order.\n\n'
          '3. The sequence gets longer with each round. One mistake, and it is Game Over!',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('GOT IT', style: TextStyle(color: AppColors.padBlue, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}
