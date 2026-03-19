import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/game/providers/sequence_provider.dart';
import 'features/home/presentation/pages/home_page.dart';

void main() {
  runApp(const NeonSequenceApp());
}

class NeonSequenceApp extends StatelessWidget {
  const NeonSequenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SequenceProvider()),
      ],
      child: MaterialApp(
        title: 'Neon Sequence',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomePage(),
      ),
    );
  }
}
