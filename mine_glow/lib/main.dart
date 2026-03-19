import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/game/providers/mine_provider.dart';
import 'features/home/presentation/pages/home_page.dart';

void main() {
  runApp(const MineGlowApp());
}

class MineGlowApp extends StatelessWidget {
  const MineGlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MineProvider()),
      ],
      child: MaterialApp(
        title: 'Mine Glow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomePage(),
      ),
    );
  }
}
