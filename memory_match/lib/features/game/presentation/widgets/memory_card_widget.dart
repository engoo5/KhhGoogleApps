import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/game_provider.dart';

class MemoryCard extends StatelessWidget {
  final MemoryCardModel card;
  final VoidCallback onTap;

  const MemoryCard({super.key, required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: card.isFlipped || card.isMatched
              ? AppColors.cardFront
              : AppColors.cardBack,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            if (card.isMatched)
              BoxShadow(
                color: AppColors.primary.withAlpha(150),
                blurRadius: 15,
                spreadRadius: 2,
              )
            else if (card.isFlipped)
              BoxShadow(
                color: Colors.black.withAlpha(100),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
          ],
          border: card.isMatched
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Center(
          child: AnimatedOpacity(
            opacity: card.isFlipped || card.isMatched ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Text(card.content, style: const TextStyle(fontSize: 40)),
          ),
        ),
      ),
    );
  }
}
