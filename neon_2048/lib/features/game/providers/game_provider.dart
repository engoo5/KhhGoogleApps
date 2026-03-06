import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SwipeDirection { up, down, left, right }

class GameProvider extends ChangeNotifier {
  static const int gridSize = 4;
  List<List<int>> _grid = [];
  int _score = 0;
  int _highScore = 0;
  bool _isGameOver = false;
  bool _isGameWon = false;

  final Random _random = Random();

  GameProvider() {
    _initGrid();
    _loadHighScore();
  }

  List<List<int>> get grid => _grid;
  int get score => _score;
  int get highScore => _highScore;
  bool get isGameOver => _isGameOver;
  bool get isGameWon => _isGameWon;

  void _initGrid() {
    _grid = List.generate(gridSize, (_) => List.filled(gridSize, 0));
    _score = 0;
    _isGameOver = false;
    _isGameWon = false;
    _addRandomTile();
    _addRandomTile();
    notifyListeners();
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('high_score') ?? 0;
    notifyListeners();
  }

  Future<void> _updateHighScore() async {
    if (_score > _highScore) {
      _highScore = _score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('high_score', _highScore);
    }
  }

  void restartGame() {
    _initGrid();
  }

  void _addRandomTile() {
    List<Point<int>> emptyCells = [];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_grid[r][c] == 0) {
          emptyCells.add(Point(r, c));
        }
      }
    }

    if (emptyCells.isNotEmpty) {
      Point<int> randomCell = emptyCells[_random.nextInt(emptyCells.length)];
      // 10% chance for a 4, 90% chance for a 2
      _grid[randomCell.x][randomCell.y] = _random.nextDouble() < 0.9 ? 2 : 4;
    }
  }

  void handleSwipe(SwipeDirection direction) {
    if (_isGameOver) return;

    bool moved = false;
    List<List<int>> previousGrid = List.generate(
      gridSize,
      (r) => List.from(_grid[r]),
    );

    if (direction == SwipeDirection.left) {
      moved = _swipeLeft();
    } else if (direction == SwipeDirection.right) {
      moved = _swipeRight();
    } else if (direction == SwipeDirection.up) {
      moved = _swipeUp();
    } else if (direction == SwipeDirection.down) {
      moved = _swipeDown();
    }

    if (moved) {
      _addRandomTile();
      _checkGameState();
      _updateHighScore();
      notifyListeners();
    }
  }

  bool _swipeLeft() {
    bool moved = false;
    for (int r = 0; r < gridSize; r++) {
      List<int> row = _grid[r].where((val) => val != 0).toList();
      for (int i = 0; i < row.length - 1; i++) {
        if (row[i] == row[i + 1]) {
          row[i] *= 2;
          _score += row[i];
          row[i + 1] = 0;
        }
      }
      row = row.where((val) => val != 0).toList();
      while (row.length < gridSize) {
        row.add(0);
      }
      if (!listEquals(_grid[r], row)) {
        _grid[r] = row;
        moved = true;
      }
    }
    return moved;
  }

  bool _swipeRight() {
    bool moved = false;
    for (int r = 0; r < gridSize; r++) {
      List<int> row = _grid[r].where((val) => val != 0).toList();
      for (int i = row.length - 1; i > 0; i--) {
        if (row[i] == row[i - 1]) {
          row[i] *= 2;
          _score += row[i];
          row[i - 1] = 0;
        }
      }
      row = row.where((val) => val != 0).toList();
      List<int> newRow = List.filled(gridSize - row.length, 0, growable: true)
        ..addAll(row);
      if (!listEquals(_grid[r], newRow)) {
        _grid[r] = newRow;
        moved = true;
      }
    }
    return moved;
  }

  bool _swipeUp() {
    bool moved = false;
    for (int c = 0; c < gridSize; c++) {
      List<int> col = [];
      for (int r = 0; r < gridSize; r++) {
        if (_grid[r][c] != 0) col.add(_grid[r][c]);
      }
      for (int i = 0; i < col.length - 1; i++) {
        if (col[i] == col[i + 1]) {
          col[i] *= 2;
          _score += col[i];
          col[i + 1] = 0;
        }
      }
      col = col.where((val) => val != 0).toList();
      while (col.length < gridSize) {
        col.add(0);
      }
      for (int r = 0; r < gridSize; r++) {
        if (_grid[r][c] != col[r]) {
          _grid[r][c] = col[r];
          moved = true;
        }
      }
    }
    return moved;
  }

  bool _swipeDown() {
    bool moved = false;
    for (int c = 0; c < gridSize; c++) {
      List<int> col = [];
      for (int r = 0; r < gridSize; r++) {
        if (_grid[r][c] != 0) col.add(_grid[r][c]);
      }
      for (int i = col.length - 1; i > 0; i--) {
        if (col[i] == col[i - 1]) {
          col[i] *= 2;
          _score += col[i];
          col[i - 1] = 0;
        }
      }
      col = col.where((val) => val != 0).toList();
      List<int> newCol = List.filled(gridSize - col.length, 0, growable: true)
        ..addAll(col);
      for (int r = 0; r < gridSize; r++) {
        if (_grid[r][c] != newCol[r]) {
          _grid[r][c] = newCol[r];
          moved = true;
        }
      }
    }
    return moved;
  }

  void _checkGameState() {
    // Check for win
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_grid[r][c] == 2048 && !_isGameWon) {
          _isGameWon = true;
          // Let them keep playing though, just flag it once
        }
      }
    }

    // Check for empty cells
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_grid[r][c] == 0) return; // Still moves left
      }
    }

    // Check for possible merges
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (c < gridSize - 1 && _grid[r][c] == _grid[r][c + 1]) return;
        if (r < gridSize - 1 && _grid[r][c] == _grid[r + 1][c]) return;
      }
    }

    _isGameOver = true;
  }
}
