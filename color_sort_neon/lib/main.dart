import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/game/providers/level_provider.dart';
import 'features/home/presentation/pages/home_page.dart';

void main() {
  runApp(const ColorSortNeonApp());
}

class ColorSortNeonApp extends StatelessWidget {
  const ColorSortNeonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LevelProvider()),
      ],
      child: MaterialApp(
        title: 'Color Sort Neon',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomePage(),
      ),
    );
  }
}
