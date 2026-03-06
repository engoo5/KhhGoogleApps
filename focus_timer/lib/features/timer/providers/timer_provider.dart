import 'dart:async';
import 'package:flutter/material.dart';

enum TimerMode { focus, shortBreak, longBreak }

class TimerProvider extends ChangeNotifier {
  static const int focusDuration = 25 * 60;
  static const int shortBreakDuration = 5 * 60;
  static const int longBreakDuration = 15 * 60;

  TimerMode _currentMode = TimerMode.focus;
  int _timeLeft = focusDuration;
  bool _isRunning = false;
  int _pomodorosCompleted = 0;
  Timer? _timer;

  TimerMode get currentMode => _currentMode;
  int get timeLeft => _timeLeft;
  bool get isRunning => _isRunning;
  int get pomodorosCompleted => _pomodorosCompleted;

  String get timeFormatted {
    int minutes = _timeLeft ~/ 60;
    int seconds = _timeLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void switchMode(TimerMode mode) {
    pause();
    _currentMode = mode;
    switch (mode) {
      case TimerMode.focus:
        _timeLeft = focusDuration;
        break;
      case TimerMode.shortBreak:
        _timeLeft = shortBreakDuration;
        break;
      case TimerMode.longBreak:
        _timeLeft = longBreakDuration;
        break;
    }
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _timeLeft--;
        notifyListeners();
      } else {
        _handleTimerComplete();
      }
    });
  }

  void pause() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    switchMode(_currentMode);
  }

  void _handleTimerComplete() {
    pause();
    if (_currentMode == TimerMode.focus) {
      _pomodorosCompleted++;
      if (_pomodorosCompleted % 4 == 0) {
        switchMode(TimerMode.longBreak);
      } else {
        switchMode(TimerMode.shortBreak);
      }
    } else {
      switchMode(TimerMode.focus);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
