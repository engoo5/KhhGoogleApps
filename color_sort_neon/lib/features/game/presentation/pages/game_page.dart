import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/level_provider.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<LevelProvider>(
          builder: (context, lp, _) => Text(
            'LEVEL ${lp.currentLevel}',
            style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 24),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.textSecondary),
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: Consumer<LevelProvider>(
        builder: (context, lp, _) {
          return CustomPaint(
            painter: BackgroundPainter(),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Controls
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.undo),
                        onPressed: lp.canUndo ? () => lp.undo() : null,
                        color: lp.canUndo ? Colors.white : AppColors.textSecondary.withAlpha(50),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: lp.canUndo ? () => lp.restartLevel() : null,
                        color: lp.canUndo ? Colors.white : AppColors.textSecondary.withAlpha(50),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 40,
                        alignment: WrapAlignment.center,
                        children: List.generate(
                          lp.pegs.length,
                          (index) => _buildPeg(context, lp, index),
                        ),
                      ),
                    ),
                  ),
                ),

                // Win Overlay / Next Button
                if (lp.isLevelComplete)
                  Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'LEVEL CLEARED!',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => lp.nextLevel(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                          ),
                          child: const Text('NEXT LEVEL', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 100), // Spacing when won
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeg(BuildContext context, LevelProvider lp, int index) {
    bool isSelected = lp.selectedPegIndex == index;
    List<int> rings = lp.pegs[index];
    
    // Peg base dims
    double pegWidth = 46;
    double pegHeight = 160;
    double ringHeight = 32;

    return GestureDetector(
      onTap: () => lp.selectPeg(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, isSelected ? -15 : 0, 0),
        child: SizedBox(
          width: pegWidth + 20, // Hitbox
          height: pegHeight + 40, // Space for jumping ring
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // The Peg Rod (background)
              Container(
                width: 14,
                height: pegHeight,
                decoration: BoxDecoration(
                  color: AppColors.pegColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  border: Border.all(color: Colors.white.withAlpha(20), width: 1),
                ),
              ),
              // The Base
              Container(
                width: pegWidth + 20,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.pegColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withAlpha(20), width: 1),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 10, offset: const Offset(0, 5)),
                  ],
                ),
              ),
              
              // Rings
              ...List.generate(rings.length, (ringObjIndex) {
                int colorIndex = rings[ringObjIndex];
                Color ringColor = AppColors.ringColors[colorIndex % AppColors.ringColors.length];
                
                // If selected, the top ring floats up slightly
                bool isTopRing = ringObjIndex == rings.length - 1;
                double bottomOffset = 16.0 + (ringObjIndex * ringHeight);
                if (isSelected && isTopRing) {
                  bottomOffset += 20; // Float up
                }

                return AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  bottom: bottomOffset,
                  child: Container(
                    width: pegWidth,
                    height: ringHeight - 2,
                    decoration: BoxDecoration(
                      color: ringColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withAlpha(200), width: 1.5),
                      boxShadow: [
                        BoxShadow(color: ringColor.withAlpha(150), blurRadius: 12, spreadRadius: 1),
                        BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 4, offset: const Offset(0, 2)),
                      ],
                    ),
                    // Inner hollow look
                    child: Center(
                      child: Container(
                        width: 20,
                        height: ringHeight - 12,
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(80),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AppColors.ringColors[1].withAlpha(100))),
        title: const Text('How to Play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
        content: const Text(
          '1. Tap a peg to select the top ring.\n\n'
          '2. Tap another peg to drop the ring onto it.\n\n'
          '3. You can only move a ring to an empty peg, or onto a ring of the exact same color.\n\n'
          '4. Sort all colors so each peg contains only one solid color to win!',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('GOT IT', style: TextStyle(color: AppColors.ringColors[1], fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}

class BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
