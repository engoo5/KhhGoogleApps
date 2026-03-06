import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlashCard {
  String front;
  String back;
  bool mastered;

  FlashCard({required this.front, required this.back, this.mastered = false});

  Map<String, dynamic> toJson() => {
    'front': front,
    'back': back,
    'mastered': mastered,
  };

  factory FlashCard.fromJson(Map<String, dynamic> json) => FlashCard(
    front: json['front'] as String,
    back: json['back'] as String,
    mastered: json['mastered'] as bool? ?? false,
  );
}

class Deck {
  String name;
  List<FlashCard> cards;

  Deck({required this.name, List<FlashCard>? cards}) : cards = cards ?? [];

  int get totalCards => cards.length;
  int get masteredCards => cards.where((c) => c.mastered).length;
  double get progress => totalCards == 0 ? 0 : masteredCards / totalCards;

  Map<String, dynamic> toJson() => {
    'name': name,
    'cards': cards.map((c) => c.toJson()).toList(),
  };

  factory Deck.fromJson(Map<String, dynamic> json) => Deck(
    name: json['name'] as String,
    cards: (json['cards'] as List)
        .map((c) => FlashCard.fromJson(c as Map<String, dynamic>))
        .toList(),
  );
}

class DeckProvider extends ChangeNotifier {
  List<Deck> _decks = [];

  // Study state
  int _currentIndex = 0;
  bool _isFlipped = false;

  DeckProvider() {
    _loadDecks();
  }

  List<Deck> get decks => _decks;
  int get currentIndex => _currentIndex;
  bool get isFlipped => _isFlipped;

  // ─── Persistence ───
  Future<void> _loadDecks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('decks');
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data) as List<dynamic>;
      _decks = jsonList
          .map((d) => Deck.fromJson(d as Map<String, dynamic>))
          .toList();
      notifyListeners();
    }
  }

  Future<void> _saveDecks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_decks.map((d) => d.toJson()).toList());
    await prefs.setString('decks', data);
  }

  // ─── Deck CRUD ───
  void addDeck(String name) {
    _decks.add(Deck(name: name));
    _saveDecks();
    notifyListeners();
  }

  void deleteDeck(int index) {
    _decks.removeAt(index);
    _saveDecks();
    notifyListeners();
  }

  void renameDeck(int index, String newName) {
    _decks[index].name = newName;
    _saveDecks();
    notifyListeners();
  }

  // ─── Card CRUD ───
  void addCard(int deckIndex, String front, String back) {
    _decks[deckIndex].cards.add(FlashCard(front: front, back: back));
    _saveDecks();
    notifyListeners();
  }

  void editCard(int deckIndex, int cardIndex, String front, String back) {
    _decks[deckIndex].cards[cardIndex].front = front;
    _decks[deckIndex].cards[cardIndex].back = back;
    _saveDecks();
    notifyListeners();
  }

  void deleteCard(int deckIndex, int cardIndex) {
    _decks[deckIndex].cards.removeAt(cardIndex);
    _saveDecks();
    notifyListeners();
  }

  // ─── Study Mode ───
  void startStudy() {
    _currentIndex = 0;
    _isFlipped = false;
    notifyListeners();
  }

  void flipCard() {
    _isFlipped = !_isFlipped;
    notifyListeners();
  }

  void markCard(int deckIndex, bool mastered) {
    if (_currentIndex < _decks[deckIndex].cards.length) {
      _decks[deckIndex].cards[_currentIndex].mastered = mastered;
      _saveDecks();
      nextCard(deckIndex);
    }
  }

  void nextCard(int deckIndex) {
    if (_currentIndex < _decks[deckIndex].cards.length - 1) {
      _currentIndex++;
      _isFlipped = false;
      notifyListeners();
    }
  }

  void previousCard() {
    if (_currentIndex > 0) {
      _currentIndex--;
      _isFlipped = false;
      notifyListeners();
    }
  }

  void resetProgress(int deckIndex) {
    for (var card in _decks[deckIndex].cards) {
      card.mastered = false;
    }
    _saveDecks();
    notifyListeners();
  }
}
