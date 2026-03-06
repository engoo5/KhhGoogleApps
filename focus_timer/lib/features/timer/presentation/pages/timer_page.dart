import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../providers/timer_provider.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<TimerProvider>(
        builder: (context, timerProvider, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            color: _getBackgroundColor(timerProvider.currentMode),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildModeSelector(context, timerProvider),
                    const SizedBox(height: 80),
                    _buildTimerDisplay(context, timerProvider),
                    const SizedBox(height: 80),
                    _buildControls(context, timerProvider),
                    const SizedBox(height: 60),
                    _buildPomodoroCount(context, timerProvider),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getBackgroundColor(TimerMode mode) {
    switch (mode) {
      case TimerMode.focus:
        return AppColors.focusMode;
      case TimerMode.shortBreak:
        return AppColors.shortBreak;
      case TimerMode.longBreak:
        return AppColors.longBreak;
    }
  }

  Widget _buildModeSelector(BuildContext context, TimerProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ModeButton(
          title: 'Focus',
          isSelected: provider.currentMode == TimerMode.focus,
          onTap: () => provider.switchMode(TimerMode.focus),
        ),
        _ModeButton(
          title: 'Short Break',
          isSelected: provider.currentMode == TimerMode.shortBreak,
          onTap: () => provider.switchMode(TimerMode.shortBreak),
        ),
        _ModeButton(
          title: 'Long Break',
          isSelected: provider.currentMode == TimerMode.longBreak,
          onTap: () => provider.switchMode(TimerMode.longBreak),
        ),
      ],
    );
  }

  Widget _buildTimerDisplay(BuildContext context, TimerProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(40),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        provider.timeFormatted,
        style: Theme.of(context).textTheme.displayLarge,
      ),
    );
  }

  Widget _buildControls(BuildContext context, TimerProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          iconSize: 96,
          icon: Icon(
            provider.isRunning
                ? Icons.pause_circle_filled
                : Icons.play_circle_fill,
            color: Colors.white,
          ),
          onPressed: () {
            if (provider.isRunning) {
              provider.pause();
            } else {
              provider.start();
            }
          },
        ),
        const SizedBox(width: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(40),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            iconSize: 32,
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => provider.reset(),
          ),
        ),
      ],
    );
  }

  Widget _buildPomodoroCount(BuildContext context, TimerProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Pomodoros: ${provider.pomodorosCompleted}',
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 20,
          color: Colors.white.withAlpha(220),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black.withAlpha(80) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
