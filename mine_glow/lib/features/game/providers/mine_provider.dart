import 'dart:math';
import 'package:flutter/material.dart';

enum GameState { idle, playing, won, lost }

class Tile {
  final int row;
  final int col;
  bool isMine;
  bool isRevealed;
  bool isFlagged;
  int neighborMines;

  Tile({
    required this.row,
    required this.col,
    this.isMine = false,
    this.isRevealed = false,
    this.isFlagged = false,
    this.neighborMines = 0,
  });
}

class MineProvider extends ChangeNotifier {
  List<List<Tile>> _grid = [];
  int _rows = 12;
  int _cols = 10;
  int _mineCount = 15;
  
  GameState _gameState = GameState.idle;
  int _flagsPlaced = 0;
  
  DateTime? _startTime;
  int _timeElapsedSeconds = 0;

  // Getters
  List<List<Tile>> get grid => _grid;
  int get rows => _rows;
  int get cols => _cols;
  GameState get gameState => _gameState;
  int get flagsPlaced => _flagsPlaced;
  int get minesRemaining => _mineCount - _flagsPlaced;
  int get timeElapsed => _timeElapsedSeconds;

  void setDifficulty(int difficulty) {
    if (difficulty == 0) { // Easy
      _rows = 10; _cols = 8; _mineCount = 10;
    } else if (difficulty == 1) { // Medium
      _rows = 14; _cols = 10; _mineCount = 25;
    } else { // Hard
      _rows = 18; _cols = 12; _mineCount = 40;
    }
    startGame();
  }

  void startGame() {
    _gameState = GameState.playing;
    _flagsPlaced = 0;
    _startTime = DateTime.now();
    _timeElapsedSeconds = 0;

    // Initialize Empty Grid
    _grid = List.generate(
      _rows,
      (r) => List.generate(_cols, (c) => Tile(row: r, col: c)),
    );

    // Place Mines
    int placedMines = 0;
    final random = Random();
    while (placedMines < _mineCount) {
      int r = random.nextInt(_rows);
      int c = random.nextInt(_cols);
      if (!_grid[r][c].isMine) {
        _grid[r][c].isMine = true;
        placedMines++;
      }
    }

    // Calculate neighbors
    for (int r = 0; r < _rows; r++) {
      for (int c = 0; c < _cols; c++) {
        if (!_grid[r][c].isMine) {
          _grid[r][c].neighborMines = _countMines(r, c);
        }
      }
    }

    notifyListeners();
  }

  int _countMines(int row, int col) {
    int count = 0;
    for (int i = -1; i <= 1; i++) {
      for (int j = -1; j <= 1; j++) {
        if (i == 0 && j == 0) continue;
        int r = row + i;
        int c = col + j;
        if (r >= 0 && r < _rows && c >= 0 && c < _cols) {
          if (_grid[r][c].isMine) count++;
        }
      }
    }
    return count;
  }

  void revealTile(int row, int col) {
    if (_gameState != GameState.playing) return;
    
    Tile tile = _grid[row][col];
    if (tile.isRevealed || tile.isFlagged) return;

    // First click logic: guarantee a safe first click
    if (_isFirstClick()) {
      if (tile.isMine || tile.neighborMines > 0) {
        // Regenerate grid until safe
        while (_grid[row][col].isMine || _grid[row][col].neighborMines > 0) {
          startGame();
        }
        tile = _grid[row][col];
      }
    }

    tile.isRevealed = true;

    if (tile.isMine) {
      _gameOver(false);
      return;
    }

    if (tile.neighborMines == 0) {
      _floodFill(row, col);
    }

    _checkWinCondition();
    notifyListeners();
  }

  bool _isFirstClick() {
    for (var r in _grid) {
      for (var t in r) {
        if (t.isRevealed) return false;
      }
    }
    return true;
  }

  void _floodFill(int row, int col) {
    for (int i = -1; i <= 1; i++) {
      for (int j = -1; j <= 1; j++) {
        int r = row + i;
        int c = col + j;
        if (r >= 0 && r < _rows && c >= 0 && c < _cols) {
          Tile neighbor = _grid[r][c];
          if (!neighbor.isRevealed && !neighbor.isFlagged && !neighbor.isMine) {
            neighbor.isRevealed = true;
            if (neighbor.neighborMines == 0) {
              _floodFill(r, c);
            }
          }
        }
      }
    }
  }

  void toggleFlag(int row, int col) {
    if (_gameState != GameState.playing) return;
    
    Tile tile = _grid[row][col];
    if (tile.isRevealed) return;

    if (tile.isFlagged) {
      tile.isFlagged = false;
      _flagsPlaced--;
    } else {
      if (_flagsPlaced < _mineCount) {
        tile.isFlagged = true;
        _flagsPlaced++;
      }
    }
    
    _checkWinCondition();
    notifyListeners();
  }

  void _checkWinCondition() {
    int unrevealedCount = 0;
    for (var row in _grid) {
      for (var tile in row) {
        if (!tile.isRevealed) unrevealedCount++;
      }
    }

    if (unrevealedCount == _mineCount) {
      _gameOver(true);
    }
  }

  void _gameOver(bool won) {
    _gameState = won ? GameState.won : GameState.lost;
    // Reveal all mines if lost, or flag all mines if won
    for (var row in _grid) {
      for (var tile in row) {
        if (tile.isMine) {
          if (won) {
            tile.isFlagged = true;
          } else {
            tile.isRevealed = true;
          }
        }
      }
    }
    notifyListeners();
  }

  void updateTimer() {
    if (_gameState == GameState.playing && _startTime != null) {
      _timeElapsedSeconds = DateTime.now().difference(_startTime!).inSeconds;
      notifyListeners();
    }
  }
}
