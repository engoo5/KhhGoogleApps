import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../result/presentation/pages/result_page.dart';
import '../../providers/quiz_provider.dart';
import '../widgets/answer_button.dart';

class QuizPage extends StatelessWidget {
  const QuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => QuizProvider(),
      child: const QuizView(),
    );
  }
}

class QuizView extends StatelessWidget {
  const QuizView({super.key});

  void _handleAnswer(
    BuildContext context,
    int option,
    QuizProvider provider,
  ) async {
    provider.checkAnswer(option);

    // Wait to show the correct/incorrect colors
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!context.mounted) return;

    if (provider.questionCount >= QuizProvider.maxQuestions) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, anim1, anim2) => ResultPage(
            score: provider.score,
            total: QuizProvider.maxQuestions * 10,
          ),
          transitionsBuilder: (context, anim1, anim2, child) {
            return FadeTransition(opacity: anim1, child: child);
          },
        ),
      );
    } else {
      provider.nextQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: const BackButton(color: Colors.white),
        title: Consumer<QuizProvider>(
          builder: (context, provider, _) {
            return Text(
              'Question ${provider.questionCount} / ${QuizProvider.maxQuestions}',
            );
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.backgroundGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Consumer<QuizProvider>(
              builder: (context, provider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Score: ${provider.score}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.amberAccent,
                          ),
                        ),
                        const Icon(
                          Icons.stars_rounded,
                          color: Colors.amberAccent,
                          size: 28,
                        ),
                      ],
                    ),
                    const Spacer(flex: 1),
                    Hero(
                      tag: 'app_icon', // Subtle hero animation from main menu
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 40,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white12, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '${provider.num1} ${provider.operatorStr} ${provider.num2} = ?',
                            style: Theme.of(
                              context,
                            ).textTheme.displayLarge?.copyWith(fontSize: 56),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    ...provider.options.map((option) {
                      return AnswerButton(
                        text: option.toString(),
                        isCorrect: provider.isAnswered
                            ? option == provider.correctAnswer
                            : null,
                        isSelected: provider.selectedAnswer == option,
                        onTap: () => _handleAnswer(context, option, provider),
                      );
                    }),
                    const Spacer(flex: 1),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
