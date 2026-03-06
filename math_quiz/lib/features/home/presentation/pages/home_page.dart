import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../features/quiz/presentation/pages/quiz_page.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.primaryGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: 'app_icon',
                  child: Container(
                    padding: const EdgeInsets.all(
                      4,
                    ), // Small padding for the border
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/icon.png',
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Math Quiz',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    shadows: [
                      const Shadow(
                        blurRadius: 15.0,
                        color: Colors.black45,
                        offset: Offset(2, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Train your brain & boost your skills',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 60),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const QuizPage(),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                      ),
                    );
                  },
                  child: const Text('START GAME'),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () async {
                    final Uri playStoreUri = Uri.parse(
                      'https://play.google.com/store/apps/details?id=com.team.developer.mathquiz',
                    );
                    if (await canLaunchUrl(playStoreUri)) {
                      await launchUrl(
                        playStoreUri,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not open Google Play Store.'),
                            backgroundColor: AppColors.wrongColor,
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(
                    Icons.star_rate_rounded,
                    color: Colors.amberAccent,
                  ),
                  label: const Text(
                    'RATE US',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
