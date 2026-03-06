import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameProvider extends ChangeNotifier {
  // Word list — common 4-6 letter English words
  static const List<String> _wordPool = [
    'FLAME',
    'BRAVE',
    'CLOUD',
    'DREAM',
    'EAGLE',
    'FROST',
    'GRACE',
    'HEART',
    'IMAGE',
    'JOKER',
    'KNIFE',
    'LIGHT',
    'MAGIC',
    'NOBLE',
    'OCEAN',
    'PEARL',
    'QUEEN',
    'RIVER',
    'STORM',
    'TOWER',
    'ULTRA',
    'VIVID',
    'WORLD',
    'XENON',
    'YOUTH',
    'BLAZE',
    'CRANE',
    'DRIFT',
    'EMBER',
    'FLASH',
    'GLOBE',
    'HONEY',
    'IVORY',
    'JEWEL',
    'KARMA',
    'LUNAR',
    'MEDAL',
    'NORTH',
    'ORBIT',
    'PIANO',
    'QUEST',
    'ROYAL',
    'SOLAR',
    'TIGER',
    'UNITE',
    'VALOR',
    'WHEEL',
    'ANGEL',
    'BENCH',
    'CHARM',
    'DANCE',
    'ELITE',
    'FANCY',
    'GIANT',
    'HASTE',
    'INDEX',
    'JUDGE',
    'KNACK',
    'LEMON',
    'MAPLE',
    'NERVE',
    'OASIS',
    'PLUME',
    'QUILT',
    'RIDER',
    'SPINE',
    'TRAIN',
    'UMBRA',
    'VAULT',
    'WITCH',
    'APPLE',
    'BEACH',
    'CHESS',
    'DELTA',
    'EXIST',
    'FOCUS',
    'GREEN',
    'HOUSE',
    'IGLOO',
    'JOLLY',
    'KAYAK',
    'LLAMA',
    'MANGO',
    'NINJA',
    'OLIVE',
    'PIZZA',
    'RADIO',
    'SALAD',
    'TABLE',
    'UNDER',
  ];

  final Random _random = Random();

  String _currentWord = '';
  String _scrambledWord = '';
  String _userAnswer = '';
  int _score = 0;
  int _highScore = 0;
  int _hintsRemaining = 3;
  int _streak = 0;
  bool _isCorrect = false;
  bool _isWrong = false;
  bool _showHint = false;
  String _hintText = '';
  List<String> _scrambledLetters = [];
  List<int> _selectedIndices = [];

  GameProvider() {
    _loadHighScore();
    _nextWord();
  }

  // Getters
  String get currentWord => _currentWord;
  String get scrambledWord => _scrambledWord;
  String get userAnswer => _userAnswer;
  int get score => _score;
  int get highScore => _highScore;
  int get hintsRemaining => _hintsRemaining;
  int get streak => _streak;
  bool get isCorrect => _isCorrect;
  bool get isWrong => _isWrong;
  bool get showHint => _showHint;
  String get hintText => _hintText;
  List<String> get scrambledLetters => _scrambledLetters;
  List<int> get selectedIndices => _selectedIndices;

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('ws_high_score') ?? 0;
    notifyListeners();
  }

  Future<void> _updateHighScore() async {
    if (_score > _highScore) {
      _highScore = _score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ws_high_score', _highScore);
    }
  }

  void _nextWord() {
    _currentWord = _wordPool[_random.nextInt(_wordPool.length)];
    _scrambledWord = _scramble(_currentWord);
    // Ensure the scrambled word is actually different
    while (_scrambledWord == _currentWord) {
      _scrambledWord = _scramble(_currentWord);
    }
    _scrambledLetters = _scrambledWord.split('');
    _userAnswer = '';
    _selectedIndices = [];
    _isCorrect = false;
    _isWrong = false;
    _showHint = false;
    _hintText = '';
    notifyListeners();
  }

  String _scramble(String word) {
    List<String> chars = word.split('');
    chars.shuffle(_random);
    return chars.join();
  }

  void selectLetter(int index) {
    if (_selectedIndices.contains(index) || _isCorrect) return;

    _selectedIndices.add(index);
    _userAnswer += _scrambledLetters[index];
    _isWrong = false;

    // Auto-check when all letters are placed
    if (_userAnswer.length == _currentWord.length) {
      checkAnswer();
    }

    notifyListeners();
  }

  void removeLetter() {
    if (_userAnswer.isEmpty || _isCorrect) return;

    _selectedIndices.removeLast();
    _userAnswer = _userAnswer.substring(0, _userAnswer.length - 1);
    _isWrong = false;
    notifyListeners();
  }

  void clearAnswer() {
    _userAnswer = '';
    _selectedIndices = [];
    _isWrong = false;
    notifyListeners();
  }

  void checkAnswer() {
    if (_userAnswer.toUpperCase() == _currentWord) {
      _isCorrect = true;
      _isWrong = false;
      _streak++;
      // Score: base 10 + streak bonus
      _score += 10 + (_streak * 2);
      _updateHighScore();
    } else {
      _isWrong = true;
      _streak = 0;
    }
    notifyListeners();
  }

  void useHint() {
    if (_hintsRemaining <= 0 || _isCorrect) return;

    _hintsRemaining--;
    // Reveal the first unrevealed letter
    int revealIndex = _userAnswer.length;
    if (revealIndex < _currentWord.length) {
      String letterToReveal = _currentWord[revealIndex];
      _hintText = 'Next letter is "$letterToReveal"';
      _showHint = true;
    }
    notifyListeners();
  }

  void nextRound() {
    _nextWord();
  }

  void skipWord() {
    _streak = 0;
    _nextWord();
  }

  void restartGame() {
    _score = 0;
    _streak = 0;
    _hintsRemaining = 3;
    _nextWord();
  }
}
