import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import 'dart:async';
import '../models/card_item.dart';
import '../utils/game_themes.dart';
import '../utils/audio_manager.dart';
import '../providers/game_provider.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;
  final int cardCount;

  GameScreen({required this.difficulty, required this.cardCount});

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<CardItem> cards = [];
  List<int> flippedIndices = [];
  int moves = 0;
  int matches = 0;
  bool isChecking = false;
  late Timer gameTimer;
  int seconds = 0;
  String selectedTheme = 'animals';
  late AnimationController _shakeController;
  late AnimationController _celebrationController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _celebrationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    initializeGame();
    startTimer();
  }

  void startTimer() {
    gameTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() => seconds++);
    });
  }

  void initializeGame() {
    cards.clear();
    int pairCount = widget.cardCount ~/ 2;
    List<String> selectedEmojis = GameThemes.themes[selectedTheme]!
        .take(pairCount)
        .toList();
    List<String> gameEmojis = [...selectedEmojis, ...selectedEmojis];
    gameEmojis.shuffle(Random());

    for (String emoji in gameEmojis) {
      cards.add(CardItem(emoji: emoji));
    }

    moves = 0;
    matches = 0;
    flippedIndices.clear();
    setState(() {});
  }

  void flipCard(int index) {
    if (isChecking || cards[index].isFlipped || cards[index].isMatched) return;
    if (flippedIndices.length >= 2) return;

    AudioManager.playCardFlip();
    setState(() {
      cards[index].isFlipped = true;
      flippedIndices.add(index);
    });

    if (flippedIndices.length == 2) {
      moves++;
      isChecking = true;

      Future.delayed(Duration(milliseconds: 800), () {
        checkMatch();
      });
    }
  }

  void checkMatch() {
    int first = flippedIndices[0];
    int second = flippedIndices[1];

    if (cards[first].emoji == cards[second].emoji) {
      AudioManager.playMatch();
      setState(() {
        cards[first].isMatched = true;
        cards[second].isMatched = true;
        matches++;
      });

      if (matches == widget.cardCount ~/ 2) {
        gameTimer.cancel();
        AudioManager.playVictory();
        _celebrationController.forward();
        showWinDialog();
      }
    } else {
      AudioManager.playMatchFail();
      _shakeController.forward().then((_) => _shakeController.reset());
      setState(() {
        cards[first].isFlipped = false;
        cards[second].isFlipped = false;
      });
    }

    setState(() {
      flippedIndices.clear();
      isChecking = false;
    });
  }

  void showWinDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text('🎉 Victory! 🎉'),
            Spacer(),
            Text('${_getStarRating()}', style: TextStyle(fontSize: 24)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Difficulty: ${widget.difficulty.toUpperCase()}',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('Moves: $moves'),
            Text('Time: ${_formatTime(seconds)}'),
            Text(
              'Score: ${_calculateScore()}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Home'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                seconds = 0;
                initializeGame();
                startTimer();
              });
            },
            child: Text('Play Again'),
          ),
        ],
      ),
    );
  }

  String _getStarRating() {
    int score = _calculateScore();
    if (score >= 900) return '⭐⭐⭐';
    if (score >= 700) return '⭐⭐';
    return '⭐';
  }

  int _calculateScore() {
    int baseScore = 1000;
    int movePenalty = moves * 10;
    int timePenalty = seconds * 2;
    return max(100, baseScore - movePenalty - timePenalty);
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    int crossAxisCount = widget.cardCount == 16
        ? 4
        : widget.cardCount == 24
        ? 4
        : 6;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.difficulty.toUpperCase()} Mode'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.palette),
            onSelected: (theme) {
              setState(() {
                selectedTheme = theme;
                initializeGame();
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'animals', child: Text('🐶 Animals')),
              PopupMenuItem(value: 'food', child: Text('🍎 Food')),
              PopupMenuItem(value: 'space', child: Text('🌟 Space')),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple[100]!, Colors.pink[100]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Game Stats
            Container(
              padding: EdgeInsets.all(15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildGameStat('Moves', '$moves', Icons.touch_app),
                  _buildGameStat(
                    'Pairs',
                    '$matches/${widget.cardCount ~/ 2}',
                    Icons.favorite,
                  ),
                  _buildGameStat('Time', _formatTime(seconds), Icons.timer),
                ],
              ),
            ),

            // Game Grid
            Expanded(
              child: AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      _shakeController.value *
                          10 *
                          sin(_shakeController.value * pi * 10),
                      0,
                    ),
                    child: GridView.builder(
                      padding: EdgeInsets.all(15),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: cards.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => flipCard(index),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              gradient:
                                  cards[index].isFlipped ||
                                      cards[index].isMatched
                                  ? LinearGradient(
                                      colors: [Colors.white, Colors.grey[100]!],
                                    )
                                  : LinearGradient(
                                      colors: [
                                        Colors.purple[400]!,
                                        Colors.pink[400]!,
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 5,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child:
                                  cards[index].isFlipped ||
                                      cards[index].isMatched
                                  ? Text(
                                      cards[index].emoji,
                                      style: TextStyle(
                                        fontSize: widget.cardCount > 24
                                            ? 20
                                            : 25,
                                      ),
                                    )
                                  : Icon(
                                      Icons.help_outline,
                                      size: widget.cardCount > 24 ? 20 : 25,
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        ).animate().scale(
                          delay: Duration(milliseconds: index * 50),
                          duration: 300.ms,
                        );
                      },
                    ),
                  );
                },
              ),
            ),

            // Reset Button
            Padding(
              padding: EdgeInsets.all(15),
              child: ElevatedButton.icon(
                onPressed: () {
                  AudioManager.playButtonPress();
                  gameTimer.cancel();
                  setState(() {
                    seconds = 0;
                    initializeGame();
                    startTimer();
                  });
                },
                icon: Icon(Icons.refresh),
                label: Text('Reset Game'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ).animate().slideY(begin: 1, duration: 500.ms),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.purple, size: 24),
        SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  @override
  void dispose() {
    gameTimer.cancel();
    _shakeController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }
}
