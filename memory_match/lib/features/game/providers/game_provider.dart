import 'package:flutter/foundation.dart';

class MemoryCardModel {
  final int id;
  final String content;
  bool isFlipped;
  bool isMatched;

  MemoryCardModel({
    required this.id,
    required this.content,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

class GameProvider extends ChangeNotifier {
  List<MemoryCardModel> _cards = [];
  int _moves = 0;
  bool _isGameOver = false;
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🐶', '🐱', '🦊', '🐻', '🐼', '🐨', '🐯', '🦁'];

  GameProvider() {
    _initializeGame();
  }

  List<MemoryCardModel> get cards => _cards;
  int get moves => _moves;
  bool get isGameOver => _isGameOver;

  void restartGame() {
    _initializeGame();
  }

  void _initializeGame() {
    _moves = 0;
    _isGameOver = false;
    _firstSelectedIndex = null;
    _isProcessing = false;
    _cards = [];

    // Create 8 pairs (4x4 grid)
    int currentId = 0;
    for (String emoji in _emojis) {
      _cards.add(MemoryCardModel(id: currentId++, content: emoji));
      _cards.add(MemoryCardModel(id: currentId++, content: emoji));
    }

    // Shuffle the cards
    _cards.shuffle();
    notifyListeners();
  }

  Future<void> flipCard(int index) async {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched) {
      return;
    }

    _cards[index].isFlipped = true;
    notifyListeners();

    if (_firstSelectedIndex == null) {
      // This is the first card flipped in a turn
      _firstSelectedIndex = index;
    } else {
      // This is the second card flipped in a turn
      _moves++;
      _isProcessing = true;
      notifyListeners();

      int firstIndex = _firstSelectedIndex!;

      if (_cards[firstIndex].content == _cards[index].content) {
        // Match found!
        _cards[firstIndex].isMatched = true;
        _cards[index].isMatched = true;
        _checkGameOver();
        _isProcessing = false;
        _firstSelectedIndex = null;
        notifyListeners();
      } else {
        // No match, flip them back after a short delay
        await Future.delayed(const Duration(milliseconds: 800));
        _cards[firstIndex].isFlipped = false;
        _cards[index].isFlipped = false;
        _isProcessing = false;
        _firstSelectedIndex = null;
        notifyListeners();
      }
    }
  }

  void _checkGameOver() {
    _isGameOver = _cards.every((card) => card.isMatched);
  }
}
