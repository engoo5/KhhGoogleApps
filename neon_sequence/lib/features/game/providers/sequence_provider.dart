import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum NeonPad { blue, pink, green, amber }

class SequenceProvider extends ChangeNotifier {
  final List<NeonPad> _sequence = [];
  int _userStep = 0;
  int _score = 0;
  int _highScore = 0;
  bool _isPlayingSequence = false;
  bool _isGameOver = false;

  // Track the currently lit pad for visual feedback
  NeonPad? _activePad;

  SequenceProvider() {
    _loadHighScore();
  }

  // Getters
  int get score => _score;
  int get highScore => _highScore;
  bool get isPlayingSequence => _isPlayingSequence;
  bool get isGameOver => _isGameOver;
  NeonPad? get activePad => _activePad;

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('neon_sequence_high_score') ?? 0;
    notifyListeners();
  }

  Future<void> _updateHighScore() async {
    if (_score > _highScore) {
      _highScore = _score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('neon_sequence_high_score', _highScore);
    }
  }

  void startGame() {
    _sequence.clear();
    _score = 0;
    _isGameOver = false;
    _userStep = 0;
    _nextRound();
  }

  void _nextRound() {
    // Add a new random pad to the sequence
    final nextPad = NeonPad.values[Random().nextInt(NeonPad.values.length)];
    _sequence.add(nextPad);
    _userStep = 0;
    _playSequence();
  }

  Future<void> _playSequence() async {
    _isPlayingSequence = true;
    notifyListeners();

    // Short pause before starting sequence
    await Future.delayed(const Duration(milliseconds: 500));

    for (var pad in _sequence) {
      _activePad = pad;
      HapticFeedback.lightImpact(); // Simple haptic feedback
      notifyListeners();

      // How long the pad lights up (gets faster as sequence gets longer, min 250ms)
      int duration = max(250, 600 - (_sequence.length * 20));
      await Future.delayed(Duration(milliseconds: duration));

      _activePad = null;
      notifyListeners();

      // Small gap between pads
      await Future.delayed(const Duration(milliseconds: 150));
    }

    _isPlayingSequence = false;
    notifyListeners();
  }

  void onPadTapped(NeonPad pad) async {
    if (_isPlayingSequence || _isGameOver) return;

    // Light up pad visually
    _activePad = pad;
    HapticFeedback.mediumImpact();
    notifyListeners();

    // Check if correct
    if (_sequence[_userStep] == pad) {
      // Correct!
      _userStep++;
      if (_userStep == _sequence.length) {
        // Completed the sequence
        _score++;
        _updateHighScore();
        
        // Wait for light to turn off before next round
        await Future.delayed(const Duration(milliseconds: 200));
        _activePad = null;
        notifyListeners();
        
        _nextRound();
      } else {
        // Just turn off light after a moment
        await Future.delayed(const Duration(milliseconds: 200));
        _activePad = null;
        notifyListeners();
      }
    } else {
      // Wrong! Game Over.
      HapticFeedback.heavyImpact();
      _isGameOver = true;
      _activePad = null;
      notifyListeners();
    }
  }
}
