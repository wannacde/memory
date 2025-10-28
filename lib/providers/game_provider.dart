import 'package:flutter/foundation.dart';
import '../models/player.dart';
import '../models/zodiac_card.dart';
import '../utils/zodiac_data.dart';

class GameProvider extends ChangeNotifier {
  List<ZodiacCard> _cards = [];
  List<int> _flippedIndices = [];
  Player _player1 = Player(name: 'Player 1');
  Player _player2 = Player(name: 'Player 2');
  Player _currentPlayer = Player(name: 'Player 1');
  bool _isChecking = false;
  bool _canFlip = true;
  String? _activeElement;
  int _turnCounter = 0;
  bool _nextMatchDouble = false;
  bool _gameEnded = false;

  // Getters
  List<ZodiacCard> get cards => _cards;
  List<int> get flippedIndices => _flippedIndices;
  Player get player1 => _player1;
  Player get player2 => _player2;
  Player get currentPlayer => _currentPlayer;
  bool get isChecking => _isChecking;
  bool get canFlip => _canFlip;
  String? get activeElement => _activeElement;
  int get turnCounter => _turnCounter;
  bool get nextMatchDouble => _nextMatchDouble;
  bool get gameEnded => _gameEnded;

  void initializeGame({bool vsAI = false}) {
    _cards = ZodiacData.generateDeck();
    _player1 = Player(name: vsAI ? 'You' : 'Player 1');
    _player2 = Player(name: vsAI ? 'AI' : 'Player 2', isAI: vsAI);
    _currentPlayer = _player1;
    _flippedIndices.clear();
    _canFlip = true;
    _isChecking = false;
    _activeElement = null;
    _turnCounter = 0;
    _nextMatchDouble = false;
    _gameEnded = false;
    notifyListeners();
  }

  void flipCard(int index) {
    if (!_canFlip || _isChecking || _cards[index].isFlipped || _cards[index].isMatched) return;
    if (_flippedIndices.length >= 2) return;

    _cards[index].isFlipped = true;
    _flippedIndices.add(index);
    notifyListeners();

    if (_flippedIndices.length == 2) {
      _canFlip = false;
      _isChecking = true;
      notifyListeners();
    }
  }

  void checkMatch() {
    if (_flippedIndices.length != 2) return;

    int first = _flippedIndices[0];
    int second = _flippedIndices[1];

    if (_cards[first].name == _cards[second].name) {
      // Match success
      int basePoints = 10;
      if (_nextMatchDouble) {
        basePoints *= 2;
        _nextMatchDouble = false;
      }

      _cards[first].isMatched = true;
      _cards[second].isMatched = true;
      _currentPlayer.addCard(_cards[first].name);
      _currentPlayer.addCard(_cards[second].name);
      _currentPlayer.score += basePoints;
      _currentPlayer.energy += 1.0;

      // Check game end
      if (_cards.every((card) => card.isMatched)) {
        _gameEnded = true;
      }
    } else {
      // Match failed
      _currentPlayer.energy += 0.2;
      _cards[first].isFlipped = false;
      _cards[second].isFlipped = false;
    }

    _flippedIndices.clear();
    _isChecking = false;
    _canFlip = true;
    notifyListeners();
  }

  void switchTurn() {
    _turnCounter++;
    _currentPlayer = _currentPlayer == _player1 ? _player2 : _player1;
    notifyListeners();
  }

  void setActiveElement(String? element) {
    _activeElement = element;
    notifyListeners();
  }

  void setNextMatchDouble(bool value) {
    _nextMatchDouble = value;
    notifyListeners();
  }

  void resetGame() {
    initializeGame();
  }
}