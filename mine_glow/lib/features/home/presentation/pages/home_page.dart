import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../game/presentation/pages/game_page.dart';
import '../../../game/providers/mine_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _rateApp() async {
    final Uri url = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.team.developer.mineglow',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _startGame(BuildContext context, int difficulty) {
    context.read<MineProvider>().setDifficulty(difficulty);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GamePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.background, Color(0xFF05050A)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                // App icon graphic
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.numberColors[1]!.withAlpha(150), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.numberColors[1]!.withAlpha(80),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset('assets/icon.png', fit: BoxFit.cover, errorBuilder: (c, e, s) {
                      return Icon(Icons.grid_on, size: 50, color: AppColors.numberColors[1]);
                    }),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'MINE GLOW',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 38,
                    height: 1.2,
                    letterSpacing: 4,
                    shadows: [
                      Shadow(color: AppColors.numberColors[1]!.withAlpha(100), blurRadius: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'NEON SWEEPER',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    letterSpacing: 4,
                  ),
                ),
                const Spacer(flex: 2),
                
                // Difficulty Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  child: Column(
                    children: [
                      _buildDiffButton(context, 'EASY', 0, AppColors.correct),
                      const SizedBox(height: 16),
                      _buildDiffButton(context, 'MEDIUM', 1, AppColors.warning),
                      const SizedBox(height: 16),
                      _buildDiffButton(context, 'HARD', 2, AppColors.wrong),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                TextButton.icon(
                  onPressed: _rateApp,
                  icon: Icon(Icons.star, color: AppColors.numberColors[3]!.withAlpha(200)),
                  label: Text(
                    'RATE US',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.numberColors[3]!.withAlpha(200),
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiffButton(BuildContext context, String text, int diff, Color color) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _startGame(context, diff),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.surface,
          side: BorderSide(color: color.withAlpha(150), width: 2),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 8,
          shadowColor: color.withAlpha(80),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: color,
            fontSize: 18,
            letterSpacing: 3,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
