import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LevelProvider extends ChangeNotifier {
  int _currentLevel = 1;
  int _highLevel = 1;
  bool _isLevelComplete = false;
  
  // A peg is a list of color indices. Index 0 is bottom, last index is top.
  List<List<int>> _pegs = [];
  final int _pegCapacity = 4;
  
  int? _selectedPegIndex;
  
  // History for standard undo stack
  final List<List<List<int>>> _history = [];

  LevelProvider() {
    _loadHighLevel();
  }

  int get currentLevel => _currentLevel;
  int get highLevel => _highLevel;
  bool get isLevelComplete => _isLevelComplete;
  List<List<int>> get pegs => _pegs;
  int get pegCapacity => _pegCapacity;
  int? get selectedPegIndex => _selectedPegIndex;
  bool get canUndo => _history.isNotEmpty;

  Future<void> _loadHighLevel() async {
    final prefs = await SharedPreferences.getInstance();
    _highLevel = prefs.getInt('color_sort_high_level') ?? 1;
    _currentLevel = _highLevel;
    generateLevel();
  }

  Future<void> _updateHighLevel() async {
    if (_currentLevel > _highLevel) {
      _highLevel = _currentLevel;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('color_sort_high_level', _highLevel);
    }
  }

  void generateLevel() {
    _isLevelComplete = false;
    _selectedPegIndex = null;
    _history.clear();
    
    // Difficulty curve
    // Level 1: 3 colors, 5 pegs (2 empty)
    // Level 5: 4 colors, 6 pegs
    // Level 10: 5 colors, 7 pegs
    int numColors = min(3 + (_currentLevel ~/ 4), 8); // Max 8 colors
    int numPegs = numColors + 2; // Always 2 empty pegs to allow sorting

    _pegs = List.generate(numPegs, (_) => []);

    // Create a solved state: fill `numColors` pegs with exactly 4 rings of the same color
    for (int i = 0; i < numColors; i++) {
      _pegs[i] = List.generate(_pegCapacity, (_) => i);
    }

    // Shuffle the puzzle by simulating random reverse moves
    int shuffleMoves = 30 + (_currentLevel * 5); // More shuffles for higher levels
    Random rand = Random();

    for (int move = 0; move < shuffleMoves; move++) {
      // Pick a random peg that is somewhat full
      var nonEmptyPegs = [for (var i = 0; i < numPegs; i++) if (_pegs[i].isNotEmpty) i];
      if (nonEmptyPegs.isEmpty) continue;
      
      int sourceIndex = nonEmptyPegs[rand.nextInt(nonEmptyPegs.length)];
      
      // Pick a random destination that has space
      var notFullPegs = [for (var i = 0; i < numPegs; i++) if (_pegs[i].length < _pegCapacity && i != sourceIndex) i];
      if (notFullPegs.isEmpty) continue;
      
      int destIndex = notFullPegs[rand.nextInt(notFullPegs.length)];

      // For reverse shuffle, any move is allowed (we are scrambling)
      int colorToMove = _pegs[sourceIndex].removeLast();
      _pegs[destIndex].add(colorToMove);
    }

    // Verify it's actually not fully solved
    if (_checkWinCondition()) {
      generateLevel(); // Rare, just regen
      return;
    }

    notifyListeners();
  }

  void _saveHistory() {
    // Deep copy current state
    List<List<int>> snapshot = _pegs.map((peg) => List<int>.from(peg)).toList();
    _history.add(snapshot);
  }

  void undo() {
    if (_history.isNotEmpty && !_isLevelComplete) {
      _pegs = _history.removeLast();
      _selectedPegIndex = null;
      notifyListeners();
    }
  }

  void restartLevel() {
    if (_history.isNotEmpty && !_isLevelComplete) {
      _pegs = _history.first;
      _history.clear();
      _selectedPegIndex = null;
      notifyListeners();
    }
  }

  void selectPeg(int index) {
    if (_isLevelComplete) return;

    if (_selectedPegIndex == null) {
      // Only select if it has rings
      if (_pegs[index].isNotEmpty) {
        _selectedPegIndex = index;
        notifyListeners();
      }
    } else {
      if (_selectedPegIndex == index) {
        // Deselect
        _selectedPegIndex = null;
        notifyListeners();
      } else {
        // Attempt move
        if (_isValidMove(_selectedPegIndex!, index)) {
          _saveHistory();
          int colorToMove = _pegs[_selectedPegIndex!].removeLast();
          _pegs[index].add(colorToMove);
          _selectedPegIndex = null;
          
          if (_checkWinCondition()) {
            _isLevelComplete = true;
          }
          notifyListeners();
        } else {
          // Change selection if clicking another valid source peg, else just jiggle/ignore
          if (_pegs[index].isNotEmpty) {
             _selectedPegIndex = index;
             notifyListeners();
          }
        }
      }
    }
  }

  bool _isValidMove(int source, int dest) {
    if (_pegs[source].isEmpty) return false;
    if (_pegs[dest].length >= _pegCapacity) return false;
    
    // Valid if target is empty, or target top ring matches source top ring
    if (_pegs[dest].isEmpty) return true;
    return _pegs[source].last == _pegs[dest].last;
  }

  bool _checkWinCondition() {
    for (var peg in _pegs) {
      if (peg.isNotEmpty) {
        // Must be full
        if (peg.length < _pegCapacity) return false;
        // Must all be the same color
        int color = peg.first;
        if (!peg.every((c) => c == color)) return false;
      }
    }
    return true;
  }

  void nextLevel() {
    _currentLevel++;
    _updateHighLevel();
    generateLevel();
  }
}
