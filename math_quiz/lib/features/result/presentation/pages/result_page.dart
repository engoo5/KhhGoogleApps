import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../home/presentation/pages/home_page.dart';

class ResultPage extends StatelessWidget {
  final int score;
  final int total;

  const ResultPage({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    final double percentage = score / total;
    String message;
    Color messageColor;

    if (percentage == 1.0) {
      message = "Perfect! 🏆";
      messageColor = Colors.amber;
    } else if (percentage >= 0.7) {
      message = "Great Job! 🌟";
      messageColor = AppColors.correctColor;
    } else if (percentage >= 0.5) {
      message = "Good Effort! 👍";
      messageColor = AppColors.accentColor;
    } else {
      message = "Keep Practicing! 💪";
      messageColor = Colors.orangeAccent;
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.backgroundGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                message,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: messageColor,
                  shadows: [
                    Shadow(
                      color: messageColor.withOpacity(0.4),
                      blurRadius: 15,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 50,
                  horizontal: 60,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(
                    color: messageColor.withOpacity(0.5),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: messageColor.withOpacity(0.15),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'SCORE',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        letterSpacing: 4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$score',
                      style: Theme.of(
                        context,
                      ).textTheme.displayLarge?.copyWith(fontSize: 72),
                    ),
                    Text(
                      'OUT OF $total',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 70),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, anim1, anim2) => const HomePage(),
                      transitionsBuilder: (context, anim1, anim2, child) {
                        return FadeTransition(opacity: anim1, child: child);
                      },
                    ),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('PLAY AGAIN'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
