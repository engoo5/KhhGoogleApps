import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../game/presentation/pages/game_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _rateApp() async {
    final Uri url = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.team.developer.colorsort',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.background, Color(0xFF080812)],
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
                    border: Border.all(
                      color: AppColors.ringColors[0].withAlpha(150),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ringColors[1].withAlpha(80),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      'assets/icon.png',
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) {
                        return Icon(
                          Icons.apps,
                          size: 50,
                          color: AppColors.ringColors[0],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'COLOR SORT NEON',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 36,
                    height: 1.2,
                    letterSpacing: 4,
                    shadows: [
                      Shadow(
                        color: AppColors.ringColors[0].withAlpha(100),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'NEON PUZZLE',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    letterSpacing: 4,
                  ),
                ),
                const Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GamePage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.ringColors[1], // Electric Blue
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 10,
                        shadowColor: AppColors.ringColors[1].withAlpha(150),
                      ),
                      child: Text(
                        'START MISSION',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.black,
                          fontSize: 18,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: _rateApp,
                  icon: Icon(
                    Icons.star,
                    color: AppColors.ringColors[0].withAlpha(200),
                  ),
                  label: Text(
                    'RATE US',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.ringColors[0].withAlpha(200),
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
}
