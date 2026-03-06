import 'dart:math';
import 'package:flutter/foundation.dart';

class QuizProvider extends ChangeNotifier {
  final Random _random = Random();

  static const int maxQuestions = 10;

  int _score = 0;
  int _questionCount = 1;
  late int _num1;
  late int _num2;
  late String _operator;
  late int _correctAnswer;
  List<int> _options = [];

  bool _isAnswered = false;
  int? _selectedAnswer;

  // Getters
  int get score => _score;
  int get questionCount => _questionCount;
  int get num1 => _num1;
  int get num2 => _num2;
  String get operatorStr => _operator;
  int get correctAnswer => _correctAnswer;
  List<int> get options => _options;
  bool get isAnswered => _isAnswered;
  int? get selectedAnswer => _selectedAnswer;
  bool get isFinished => _questionCount > maxQuestions;

  QuizProvider() {
    _generateQuestion();
  }

  void resetGame() {
    _score = 0;
    _questionCount = 1;
    _generateQuestion();
    notifyListeners();
  }

  void _generateQuestion() {
    _isAnswered = false;
    _selectedAnswer = null;

    final operators = ['+', '-', '*'];
    _operator = operators[_random.nextInt(operators.length)];

    if (_operator == '+') {
      _num1 = _random.nextInt(50) + 1;
      _num2 = _random.nextInt(50) + 1;
      _correctAnswer = _num1 + _num2;
    } else if (_operator == '-') {
      _num1 = _random.nextInt(50) + 20;
      _num2 = _random.nextInt(_num1); // Ensure positive result
      _correctAnswer = _num1 - _num2;
    } else {
      _num1 = _random.nextInt(12) + 1;
      _num2 = _random.nextInt(12) + 1;
      _correctAnswer = _num1 * _num2;
    }

    _options = [_correctAnswer];
    while (_options.length < 4) {
      int wrongAnswer = _correctAnswer + (_random.nextInt(20) - 10);
      if (wrongAnswer != _correctAnswer &&
          !_options.contains(wrongAnswer) &&
          wrongAnswer >= 0) {
        _options.add(wrongAnswer);
      }
    }
    _options.shuffle();
  }

  void checkAnswer(int selected) {
    if (_isAnswered) return;

    _isAnswered = true;
    _selectedAnswer = selected;

    if (selected == _correctAnswer) {
      _score += 10;
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_questionCount < maxQuestions) {
      _questionCount++;
      _generateQuestion();
      notifyListeners();
    }
  }
}
