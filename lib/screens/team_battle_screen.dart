import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../models/zodiac_card.dart';
import '../models/player.dart';
import '../utils/zodiac_data.dart';
import '../utils/element_system.dart';

import '../utils/audio_manager.dart';

class TeamBattleScreen extends StatefulWidget {
  @override
  _TeamBattleScreenState createState() => _TeamBattleScreenState();
}

class _TeamBattleScreenState extends State<TeamBattleScreen> {
  List<ZodiacCard> cards = [];
  List<int> flippedIndices = [];

  // Team 1: Player 1 & Player 2
  Player player1 = Player(name: 'Player 1');
  Player player2 = Player(name: 'Player 2');
  int team1Score = 0;

  // Team 2: Player 3 & Player 4
  Player player3 = Player(name: 'Player 3');
  Player player4 = Player(name: 'Player 4');
  int team2Score = 0;

  Player currentPlayer = Player(name: 'Player 1');
  bool isChecking = false;
  bool canFlip = true;
  String? activeElement;
  int turnCounter = 0;

  @override
  void initState() {
    super.initState();
    initializeGame();
  }

  void initializeGame() {
    cards = ZodiacData.generateDeck();
    player1 = Player(name: 'Player 1');
    player2 = Player(name: 'Player 2');
    player3 = Player(name: 'Player 3');
    player4 = Player(name: 'Player 4');
    currentPlayer = player1;
    team1Score = 0;
    team2Score = 0;
    flippedIndices.clear();
    canFlip = true;
    activeElement = null;
    turnCounter = 0;
    setState(() {});
  }

  void flipCard(int index) {
    if (!canFlip ||
        isChecking ||
        cards[index].isFlipped ||
        cards[index].isMatched)
      return;
    if (flippedIndices.length >= 2) return;

    HapticFeedback.selectionClick();
    setState(() {
      cards[index].isFlipped = true;
      flippedIndices.add(index);
    });

    if (flippedIndices.length == 2) {
      canFlip = false;
      isChecking = true;
      Future.delayed(Duration(milliseconds: 1000), () {
        checkMatch();
      });
    }
  }

  void checkMatch() {
    int first = flippedIndices[0];
    int second = flippedIndices[1];

    if (cards[first].name == cards[second].name) {
      HapticFeedback.mediumImpact();

      int basePoints = 10;
      if (activeElement != null &&
          ElementSystem.isZodiacOfElement(cards[first].name, activeElement!)) {
        basePoints *= 2;
      }

      setState(() {
        cards[first].isMatched = true;
        cards[second].isMatched = true;
        currentPlayer.addCard(cards[first].name);
        currentPlayer.addCard(cards[second].name);
        currentPlayer.energy += 1.0;

        // Cộng điểm cho team
        if (currentPlayer == player1 || currentPlayer == player2) {
          team1Score += basePoints;
        } else {
          team2Score += basePoints;
        }
      });

      _showMatchEffect(cards[first].name, basePoints);

      if (_checkGameEnd()) {
        _showGameEndDialog();
        return;
      }
    } else {
      currentPlayer.energy += 0.2;
      setState(() {
        cards[first].isFlipped = false;
        cards[second].isFlipped = false;
      });
    }

    setState(() {
      flippedIndices.clear();
      isChecking = false;
      canFlip = true;
    });

    switchTurn();
  }

  void switchTurn() {
    turnCounter++;
    setState(() {
      // Luân phiên: P1 → P3 → P2 → P4 → P1...
      if (currentPlayer == player1) {
        currentPlayer = player3;
      } else if (currentPlayer == player3) {
        currentPlayer = player2;
      } else if (currentPlayer == player2) {
        currentPlayer = player4;
      } else {
        currentPlayer = player1;
      }
    });
  }

  void _showMatchEffect(String zodiac, int points) {
    var zodiacData = ZodiacData.zodiacs.firstWhere((z) => z['name'] == zodiac);
    String teamName = (currentPlayer == player1 || currentPlayer == player2)
        ? 'Team 1'
        : 'Team 2';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$teamName thu thập ${zodiacData['emoji']} $zodiac! (+$points điểm)',
        ),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.green,
      ),
    );
  }

  bool _checkGameEnd() {
    return cards.every((card) => card.isMatched);
  }

  void _showGameEndDialog() async {
    String winnerTeam = team1Score > team2Score ? 'Team 1' : 'Team 2';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🎉 Kết Thúc Trận Đấu Đội! 🎉'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Đội Thắng: $winnerTeam'),
            SizedBox(height: 10),
            Text('Team 1: $team1Score điểm'),
            Text('Team 2: $team2Score điểm'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              AudioManager.playButtonPress();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Trang Chủ'),
          ),
          ElevatedButton(
            onPressed: () {
              AudioManager.playButtonPress();
              Navigator.pop(context);
              initializeGame();
            },
            child: Text('Chơi Lại'),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmation() {
    // Kiểm tra xem game đã kết thúc chưa
    if (_checkGameEnd()) {
      // Game đã kết thúc, thoát luôn
      AudioManager.playButtonPress();
      Navigator.pop(context);
      return;
    }

    // Game chưa kết thúc, hiển thị dialog xác nhận
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 40),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 48,
                ),
                SizedBox(height: 16),
                Text(
                  'Thoát Game?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Bạn có chắc muốn thoát không?\nTiến trình game sẽ bị mất!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          AudioManager.playButtonPress();
                          Navigator.pop(context); // Đóng dialog
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Hủy',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          AudioManager.playButtonPress();
                          Navigator.pop(context); // Đóng dialog
                          Navigator.pop(context); // Thoát game
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          'Thoát',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chiến Đấu Đội 2v2'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => _showExitConfirmation(),
        ),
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
            // Team Stats
            Container(
              padding: EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTeamCard('Team 1', team1Score, [
                    player1,
                    player2,
                  ], Colors.blue),
                  Text(
                    'VS',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  _buildTeamCard('Team 2', team2Score, [
                    player3,
                    player4,
                  ], Colors.red),
                ],
              ),
            ),

            // Current Turn
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                'Lượt của ${currentPlayer.name}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ),

            // Game Grid
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.all(10),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5,
                ),
                itemCount: cards.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => flipCard(index),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        gradient:
                            cards[index].isFlipped || cards[index].isMatched
                            ? LinearGradient(
                                colors: [Colors.white, Colors.grey[100]!],
                              )
                            : LinearGradient(
                                colors: [
                                  Colors.purple[400]!,
                                  Colors.pink[400]!,
                                ],
                              ),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 3,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: cards[index].isFlipped || cards[index].isMatched
                            ? Text(
                                cards[index].emoji,
                                style: TextStyle(fontSize: 20),
                              )
                            : Icon(
                                Icons.help_outline,
                                size: 20,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamCard(
    String teamName,
    int score,
    List<Player> players,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            teamName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
          Text(
            '$score điểm',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ...players.map((p) => Text(p.name, style: TextStyle(fontSize: 10))),
        ],
      ),
    );
  }
}
