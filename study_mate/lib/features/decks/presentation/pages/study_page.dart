import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/deck_provider.dart';

class StudyPage extends StatelessWidget {
  final int deckIndex;
  const StudyPage({super.key, required this.deckIndex});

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
        title: Consumer<DeckProvider>(
          builder: (context, dp, _) => Text(
            dp.decks[deckIndex].name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Consumer<DeckProvider>(
        builder: (context, dp, _) {
          final deck = dp.decks[deckIndex];
          if (deck.cards.isEmpty) {
            return const Center(
              child: Text(
                'No cards in this deck',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          final card = deck.cards[dp.currentIndex];
          return Column(
            children: [
              const SizedBox(height: 10),
              // Progress indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Card ${dp.currentIndex + 1} of ${deck.totalCards}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${deck.masteredCards} mastered',
                      style: const TextStyle(
                        color: AppColors.correct,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (dp.currentIndex + 1) / deck.totalCards,
                    backgroundColor: AppColors.surface,
                    color: AppColors.primary,
                    minHeight: 6,
                  ),
                ),
              ),
              const Spacer(),
              // Flashcard
              GestureDetector(
                onTap: () => dp.flipCard(),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) {
                    final rotate = Tween(
                      begin: pi,
                      end: 0.0,
                    ).animate(animation);
                    return AnimatedBuilder(
                      animation: rotate,
                      child: child,
                      builder: (context, child) {
                        final isBack = rotate.value < (pi / 2);
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(isBack ? 0 : pi),
                          child: child,
                        );
                      },
                    );
                  },
                  child: Container(
                    key: ValueKey(dp.isFlipped),
                    width: MediaQuery.of(context).size.width * 0.85,
                    height: 280,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: dp.isFlipped
                          ? AppColors.cardBack
                          : AppColors.cardFront,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: dp.isFlipped
                            ? AppColors.accent.withAlpha(100)
                            : AppColors.primary.withAlpha(100),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (dp.isFlipped
                                      ? AppColors.accent
                                      : AppColors.primary)
                                  .withAlpha(30),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dp.isFlipped ? 'ANSWER' : 'QUESTION',
                          style: TextStyle(
                            color: dp.isFlipped
                                ? AppColors.accent
                                : AppColors.primary,
                            fontSize: 12,
                            letterSpacing: 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          dp.isFlipped ? card.back : card.front,
                          textAlign: TextAlign.center,
                          textDirection: _detectDirection(
                            dp.isFlipped ? card.back : card.front,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          dp.isFlipped ? '' : 'Tap to reveal',
                          style: TextStyle(
                            color: AppColors.textSecondary.withAlpha(150),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // Know / Don't Know buttons
              if (dp.isFlipped)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => dp.markCard(deckIndex, false),
                          icon: const Icon(Icons.close, size: 20),
                          label: const Text('Learning'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.wrong.withAlpha(80),
                            foregroundColor: AppColors.wrong,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => dp.markCard(deckIndex, true),
                          icon: const Icon(Icons.check, size: 20),
                          label: const Text('Know It'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.correct.withAlpha(80),
                            foregroundColor: AppColors.correct,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!dp.isFlipped)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: dp.currentIndex > 0
                            ? () => dp.previousCard()
                            : null,
                        icon: Icon(
                          Icons.arrow_back_ios,
                          color: dp.currentIndex > 0
                              ? Colors.white
                              : AppColors.textSecondary.withAlpha(80),
                        ),
                      ),
                      if (card.mastered)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.correct.withAlpha(30),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.correct,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Mastered',
                                style: TextStyle(
                                  color: AppColors.correct,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      IconButton(
                        onPressed: dp.currentIndex < deck.cards.length - 1
                            ? () => dp.nextCard(deckIndex)
                            : null,
                        icon: Icon(
                          Icons.arrow_forward_ios,
                          color: dp.currentIndex < deck.cards.length - 1
                              ? Colors.white
                              : AppColors.textSecondary.withAlpha(80),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  static ui.TextDirection _detectDirection(String text) {
    if (text.isEmpty) return ui.TextDirection.ltr;
    // Check first meaningful character for RTL scripts
    final rtlRegex = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF\u0590-\u05FF\uFB1D-\uFB4F]',
    );
    return rtlRegex.hasMatch(text)
        ? ui.TextDirection.rtl
        : ui.TextDirection.ltr;
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
