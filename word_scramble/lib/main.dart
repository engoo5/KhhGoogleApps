import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/game/providers/game_provider.dart';
import 'features/home/presentation/pages/home_page.dart';

void main() {
  runApp(const WordScrambleApp());
}

class WordScrambleApp extends StatelessWidget {
  const WordScrambleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => GameProvider())],
      child: MaterialApp(
        title: 'Word Scramble',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomePage(),
      ),
    );
  }
}
