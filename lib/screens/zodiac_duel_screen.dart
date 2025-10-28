import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import 'dart:async';
import '../models/zodiac_card.dart';
import '../models/player.dart';
import '../utils/zodiac_data.dart';
import '../utils/element_system.dart';
import '../utils/event_system.dart';
import '../utils/audio_manager.dart';
import '../utils/particle_effects.dart';
import '../utils/micro_interactions.dart';
import '../utils/zodiac_theme.dart';
import '../utils/storage_helper.dart';
import '../providers/game_provider.dart';

class ZodiacDuelScreen extends StatefulWidget {
  final bool vsAI;
  final bool hardAI;

  ZodiacDuelScreen({this.vsAI = true, this.hardAI = false});

  @override
  _ZodiacDuelScreenState createState() => _ZodiacDuelScreenState();
}

class _ZodiacDuelScreenState extends State<ZodiacDuelScreen>
    with TickerProviderStateMixin {
  List<ZodiacCard> cards = [];
  List<int> flippedIndices = [];
  Player player1 = Player(name: 'Player 1');
  Player player2 = Player(name: 'Player 2', isAI: true);
  Player currentPlayer = Player(name: 'Player 1');
  bool isChecking = false;
  bool showAllCards = false;
  Timer? alertTimer;
  late AnimationController _skillController;
  late AnimationController _cardFlipController;
  int? _flippingCardIndex;
  bool canFlip = true;
  List<int> rememberedCards = [];
  String? activeElement;
  int turnCounter = 0;
  bool nextMatchDouble = false;
  int devModeClicks = 0;
  bool devModeActive = false;
  List<int> _particleCards = [];
  bool _monkeyTrickActive = false;
  Player? _monkeyTrickInitiator;

  @override
  void initState() {
    super.initState();
    _skillController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _cardFlipController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    initializeGame();
    currentPlayer = player1;
    AudioManager.startBackgroundMusic();
    AudioManager.startAmbientSounds();
  }

  void initializeGame() {
    cards = ZodiacData.generateDeck();
    player1 = Player(name: widget.vsAI ? 'You' : 'Player 1');
    player2 = Player(name: widget.vsAI ? 'AI' : 'Player 2', isAI: widget.vsAI);
    currentPlayer = player1;
    flippedIndices.clear();
    canFlip = true;
    rememberedCards.clear();
    activeElement = null;
    turnCounter = 0;
    nextMatchDouble = false;
    devModeClicks = 0;
    devModeActive = false;
    // Reset shield status
    player1.shieldTurnsLeft = 0;
    player2.shieldTurnsLeft = 0;

    // Reset monkey trick
    _monkeyTrickActive = false;
    _monkeyTrickInitiator = null;

    setState(() {});
  }

  void flipCard(int index) {
    // Kiểm tra điều kiện cơ bản
    if (!canFlip ||
        isChecking ||
        cards[index].isFlipped ||
        cards[index].isMatched)
      return;
    if (flippedIndices.length >= 2) return;

    // Ngăn không cho lật thẻ khác khi đang animation
    if (_flippingCardIndex != null) return;

    // Kiểm tra lượt chơi - chỉ player hiện tại mới được chơi
    if (widget.vsAI && currentPlayer.isAI) return;
    if (!widget.vsAI && currentPlayer != player1 && currentPlayer != player2)
      return;

    // Kiểm tra poison
    if (currentPlayer.skipNextTurn) {
      currentPlayer.skipNextTurn = false;
      switchTurn();
      return;
    }

    // Phát âm thanh ngay khi bắt đầu animation
    AudioManager.playCardFlip();

    // Thêm thẻ vào danh sách ngay lập tức
    setState(() {
      cards[index].isFlipped = true;
      flippedIndices.add(index);
    });

    // Animation cho card flip
    _flippingCardIndex = index;
    _cardFlipController.forward().then((_) {
      setState(() {
        _flippingCardIndex = null;
      });
      _cardFlipController.reset();

      // Kiểm tra logic monkey trick
      if (_monkeyTrickActive) {
        if (flippedIndices.length == 1) {
          // Người kích hoạt đã lật 1 thẻ, chuyển sang người còn lại
          canFlip = false;
          _switchToOpponentForMonkeyTrick();
        } else if (flippedIndices.length == 2) {
          // Cả hai đã lật xong, kiểm tra kết quả
          canFlip = false;
          isChecking = true;
          Future.delayed(Duration(milliseconds: 800), () {
            _checkMonkeyTrickMatch();
          });
        }
      } else {
        // Logic bình thường
        if (flippedIndices.length == 2) {
          canFlip = false;
          isChecking = true;
          Future.delayed(Duration(milliseconds: 600), () {
            checkMatch();
          });
        }
      }
    });
  }

  void checkMatch() {
    int first = flippedIndices[0];
    int second = flippedIndices[1];

    if (cards[first].name == cards[second].name) {
      // Phát âm thanh ngay lập tức
      AudioManager.playMatch();

      // Tính điểm với element bonus
      int basePoints = 10;
      if (nextMatchDouble) {
        basePoints *= 2;
        nextMatchDouble = false;
      }

      // Element bonus
      if (activeElement != null &&
          ElementSystem.isZodiacOfElement(cards[first].name, activeElement!)) {
        basePoints *= 2;
      }

      setState(() {
        cards[first].isMatched = true;
        cards[second].isMatched = true;
        currentPlayer.addCard(cards[first].name);
        currentPlayer.addCard(cards[second].name); // Thêm cả 2 thẻ
        currentPlayer.score += basePoints;
        currentPlayer.energy += 1.0; // Thành công +1 energy
      });

      _showMatchEffect(cards[first].name, basePoints);
      _checkElementActivation();

      if (_checkGameEnd()) {
        _showGameEndDialog();
        return;
      }
    } else {
      // Phát âm thanh thất bại ngay lập tức
      AudioManager.playMatchFail();
      currentPlayer.energy += 0.2; // Thất bại +0.2 energy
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

    // Chờ âm thanh phát xong trước khi chuyển lượt
    Future.delayed(Duration(milliseconds: 800), () {
      switchTurn();
    });
  }

  void switchTurn() {
    turnCounter++;

    // Kiểm tra và giảm shield duration
    _updateShieldStatus();

    // Event mỗi 5 lượt
    if (turnCounter % 5 == 0) {
      _triggerRandomEvent();
    }

    setState(() {
      currentPlayer = currentPlayer == player1 ? player2 : player1;
    });

    if (widget.vsAI && currentPlayer.isAI && !_checkGameEnd()) {
      Future.delayed(Duration(milliseconds: 1500), () {
        _aiTurn();
      });
    }
  }

  void _aiTurn() {
    if (!canFlip || !widget.vsAI || !currentPlayer.isAI) return;

    // Reset trạng thái nếu có vấn đề
    if (flippedIndices.isNotEmpty) {
      setState(() {
        for (int i in flippedIndices) {
          if (i < cards.length) cards[i].isFlipped = false;
        }
        flippedIndices.clear();
        isChecking = false;
      });
    }

    // AI không sử dụng skill để đơn giản hóa

    // Luôn dùng _aiFlipCards() đơn giản
    _aiFlipCards();
  }

  void _aiFlipCards() {
    List<int> availableIndices = [];
    for (int i = 0; i < cards.length; i++) {
      if (!cards[i].isFlipped && !cards[i].isMatched) {
        availableIndices.add(i);
      }
    }

    if (availableIndices.length >= 2) {
      // 80% cơ hội AI sẽ tìm cặp đúng từ thẻ đã nhớ (cân bằng vì không có skill)
      if (Random().nextDouble() < 0.8 && rememberedCards.length >= 2) {
        Map<String, List<int>> knownPairs = {};

        // Tìm các cặp thẻ đã nhớ
        for (int i in rememberedCards) {
          if (i < cards.length && !cards[i].isFlipped && !cards[i].isMatched) {
            String cardName = cards[i].name;
            if (!knownPairs.containsKey(cardName)) {
              knownPairs[cardName] = [];
            }
            knownPairs[cardName]!.add(i);
          }
        }

        // Tìm cặp có thể ghép
        for (String cardName in knownPairs.keys) {
          if (knownPairs[cardName]!.length >= 2) {
            List<int> pair = knownPairs[cardName]!.take(2).toList();

            // Lật cặp đúng
            setState(() {
              cards[pair[0]].isFlipped = true;
              flippedIndices.add(pair[0]);
            });

            Future.delayed(Duration(milliseconds: 1000), () {
              setState(() {
                cards[pair[1]].isFlipped = true;
                flippedIndices.add(pair[1]);
                canFlip = false;
                isChecking = true;
              });

              Future.delayed(Duration(milliseconds: 800), () {
                checkMatch();
              });
            });
            return;
          }
        }
      }

      // Nếu không tìm được cặp hoặc không may mắn, chơi ngẫu nhiên
      availableIndices.shuffle();

      int firstCard = availableIndices[0];
      setState(() {
        cards[firstCard].isFlipped = true;
        flippedIndices.add(firstCard);
        rememberedCards.add(firstCard);
      });

      Future.delayed(Duration(milliseconds: 1000), () {
        List<int> secondOptions = [];
        for (int i = 0; i < cards.length; i++) {
          if (!cards[i].isFlipped && !cards[i].isMatched) {
            secondOptions.add(i);
          }
        }

        if (secondOptions.isNotEmpty) {
          int secondCard =
              secondOptions[Random().nextInt(secondOptions.length)];
          setState(() {
            cards[secondCard].isFlipped = true;
            flippedIndices.add(secondCard);
            rememberedCards.add(secondCard);
            canFlip = false;
            isChecking = true;
          });

          Future.delayed(Duration(milliseconds: 800), () {
            checkMatch();
          });
        }
      });
    }
  }

  void useSkill(String zodiac) {
    if (!currentPlayer.canUseSkill(zodiac)) return;

    // Luôn tiêu hao skill trước
    currentPlayer.useSkill(zodiac);
    AudioManager.playSkill(zodiac);

    // Kiểm tra shield sau khi tiêu hao skill
    Player opponent = currentPlayer == player1 ? player2 : player1;
    if (opponent.isShielded &&
        ['rat', 'tiger', 'snake', 'dragon'].contains(zodiac)) {
      opponent.isShielded = false;
      opponent.shieldTurnsLeft = 0;
      _showSkillBlocked();
      switchTurn(); // Kết thúc lượt ngay lập tức NHUNG đã tiêu hao skill
      return;
    }
    _skillController.forward().then((_) => _skillController.reset());

    switch (zodiac) {
      case 'rat': // Cướp cặp thẻ và chức năng
        _stealCardPair();
        break;
      case 'ox': // Shield - Bảo vệ 3 lượt
        currentPlayer.isShielded = true;
        currentPlayer.shieldTurnsLeft = 3;
        break;
      case 'tiger': // Tấn công - Loại bỏ skill ngẫu nhiên
        _tigerAttack();
        break;
      case 'rabbit': // May mắn
        _revealCards();
        break;
      case 'dragon': // Phá hủy - Loại bỏ 1 cặp thẻ chưa lật
        _dragonDestroy();
        break;
      case 'snake': // Độc
        _poisonOpponent();
        break;
      case 'horse': // Tốc độ - Lật thêm 1 lần
        _horseSpeed();
        return;
      case 'goat': // Hút năng lượng
        _goatDrain();
        break;
      case 'monkey': // Lừa đảo - Cả hai chỉ lật 1 thẻ
        _monkeyTrick();
        return;
      case 'rooster': // Cảnh báo
        _showAllCardsTemporarily();
        break;
      case 'dog': // Ngăn chặn skill
        _dogBlock();
        break;
      case 'pig': // Thịnh vượng - Gấp đôi điểm lần sau
        _pigBlessing();
        break;
    }

    // Luôn chuyển lượt sau khi dùng skill (trừ horse)
    switchTurn();
    setState(() {});
  }

  void _stealCardPair() {
    Player opponent = currentPlayer == player1 ? player2 : player1;

    // Tìm các cặp thẻ có thể cướp (ít nhất 2 thẻ)
    List<String> availablePairs = [];
    for (String zodiac in opponent.collection.keys) {
      if (opponent.collection[zodiac]! >= 2) {
        availablePairs.add(zodiac);
      }
    }

    if (availablePairs.isNotEmpty) {
      // Chọn ngẫu nhiên 1 cặp
      String targetZodiac =
          availablePairs[Random().nextInt(availablePairs.length)];

      // Cướp 2 thẻ (1 cặp)
      opponent.collection[targetZodiac] =
          opponent.collection[targetZodiac]! - 2;
      currentPlayer.addCard(targetZodiac);
      currentPlayer.addCard(targetZodiac);

      // Xóa skill nếu đối phương không còn đủ thẻ
      if (opponent.collection[targetZodiac]! < 2) {
        opponent.activeSkills.remove(targetZodiac);
      }

      var zodiacData = ZodiacData.zodiacs.firstWhere(
        (z) => z['name'] == targetZodiac,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🐁 Cướp cặp ${zodiacData['emoji']} $targetZodiac từ ${opponent.name}!',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _tigerAttack() {
    Player opponent = currentPlayer == player1 ? player2 : player1;
    if (opponent.activeSkills.isNotEmpty) {
      String randomSkill =
          opponent.activeSkills[Random().nextInt(opponent.activeSkills.length)];
      opponent.collection[randomSkill] = opponent.collection[randomSkill]! - 2;
      if (opponent.collection[randomSkill]! < 2) {
        opponent.activeSkills.remove(randomSkill);
      }
      var zodiacData = ZodiacData.zodiacs.firstWhere(
        (z) => z['name'] == randomSkill,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🐅 Phá hủy kỹ năng ${zodiacData['emoji']} $randomSkill của ${opponent.name}!',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _revealCards() {
    List<int> hiddenCards = [];
    for (int i = 0; i < cards.length; i++) {
      if (!cards[i].isFlipped && !cards[i].isMatched) {
        hiddenCards.add(i);
      }
    }

    if (hiddenCards.length >= 2) {
      hiddenCards.shuffle();
      for (int i = 0; i < 2 && i < hiddenCards.length; i++) {
        setState(() {
          cards[hiddenCards[i]].isFlipped = true;
        });
      }

      Future.delayed(Duration(seconds: 2), () {
        setState(() {
          for (int i = 0; i < 2 && i < hiddenCards.length; i++) {
            cards[hiddenCards[i]].isFlipped = false;
          }
        });
      });
    }
  }

  void _dragonDestroy() {
    // Tìm các cặp thẻ chưa lật
    Map<String, List<int>> unflippedPairs = {};
    for (int i = 0; i < cards.length; i++) {
      if (!cards[i].isFlipped && !cards[i].isMatched) {
        String cardName = cards[i].name;
        if (!unflippedPairs.containsKey(cardName)) {
          unflippedPairs[cardName] = [];
        }
        unflippedPairs[cardName]!.add(i);
      }
    }

    // Tìm các cặp có ít nhất 2 thẻ
    List<String> availablePairs = [];
    for (String cardName in unflippedPairs.keys) {
      if (unflippedPairs[cardName]!.length >= 2) {
        availablePairs.add(cardName);
      }
    }

    if (availablePairs.isNotEmpty) {
      String targetPair =
          availablePairs[Random().nextInt(availablePairs.length)];
      List<int> pairIndices = unflippedPairs[targetPair]!.take(2).toList();

      setState(() {
        cards[pairIndices[0]].isMatched = true;
        cards[pairIndices[1]].isMatched = true;
      });

      var zodiacData = ZodiacData.zodiacs.firstWhere(
        (z) => z['name'] == targetPair,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🐉 Phá hủy cặp ${zodiacData['emoji']} $targetPair!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _poisonOpponent() {
    Player opponent = currentPlayer == player1 ? player2 : player1;
    opponent.skipNextTurn = true;
  }

  void _goatDrain() {
    Player opponent = currentPlayer == player1 ? player2 : player1;
    double drainAmount = 2.0;
    if (opponent.energy >= drainAmount) {
      opponent.energy -= drainAmount;
      currentPlayer.energy += drainAmount;
    } else {
      currentPlayer.energy += opponent.energy;
      opponent.energy = 0;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🐐 Hút 2 năng lượng từ ${opponent.name}!'),
        backgroundColor: Colors.purple,
      ),
    );
  }

  void _showAllCardsTemporarily() {
    setState(() {
      showAllCards = true;
    });

    alertTimer = Timer(Duration(seconds: 3), () {
      setState(() {
        showAllCards = false;
      });
    });
  }

  void _showMatchEffect(String zodiac, int points) {
    var zodiacData = ZodiacData.zodiacs.firstWhere((z) => z['name'] == zodiac);
    String message =
        '${currentPlayer.name} collected ${zodiacData['emoji']} $zodiac! (+$points pts)';

    // Trigger particle effect cho cả 2 thẻ vừa match
    setState(() {
      _particleCards = [flippedIndices[0], flippedIndices[1]];
    });

    Future.delayed(Duration(milliseconds: 1200), () {
      setState(() {
        _particleCards.clear();
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _checkElementActivation() {
    String? newElement = ElementSystem.checkElementChange(
      activeElement,
      cards[flippedIndices[0]].name,
      currentPlayer.collection,
    );

    if (newElement != activeElement) {
      String? oldElement = activeElement;
      setState(() {
        activeElement = newElement;
      });

      if (newElement != null) {
        String message;
        if (oldElement == null) {
          message =
              '🌟 ${ElementSystem.elementNames[newElement]} Element Activated!';
        } else {
          message =
              '⚔️ ${ElementSystem.elementNames[newElement]} khắc ${ElementSystem.elementNames[oldElement]}! Element changed!';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$message Double points for ${ElementSystem.elementNames[newElement]} matches!',
            ),
            duration: Duration(seconds: 2),
            backgroundColor: ElementSystem.elementColors[newElement],
          ),
        );
      } else if (oldElement != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '💨 ${ElementSystem.elementNames[oldElement]} Element deactivated!',
            ),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.grey,
          ),
        );
      }
    }
  }

  void _triggerRandomEvent() {
    GameEvent event = EventSystem.getRandomEvent();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${event.emoji} ${event.name}: ${event.description}'),
        duration: Duration(seconds: 3),
        backgroundColor: Colors.purple,
      ),
    );

    // Execute event effect
    Map<String, Function> gameState = {
      'shuffleBoard': _shuffleBoard,
      'energySurge': _energySurge,
      'memoryFlash': _memoryFlash,
      'zodiacBlessing': _zodiacBlessing,
    };

    event.effect(gameState);
  }

  void _shuffleBoard() {
    List<ZodiacCard> unmatchedCards = [];
    List<int> unmatchedIndices = [];

    for (int i = 0; i < cards.length; i++) {
      if (!cards[i].isMatched) {
        unmatchedCards.add(cards[i]);
        unmatchedIndices.add(i);
      }
    }

    unmatchedCards.shuffle();

    for (int i = 0; i < unmatchedIndices.length; i++) {
      cards[unmatchedIndices[i]] = unmatchedCards[i];
    }

    setState(() {});
  }

  void _energySurge() {
    setState(() {
      player1.addEnergy(2);
      player2.addEnergy(2);
    });
  }

  void _memoryFlash() {
    setState(() {
      showAllCards = true;
    });

    Timer(Duration(seconds: 2), () {
      setState(() {
        showAllCards = false;
      });
    });
  }

  void _zodiacBlessing() {
    setState(() {
      nextMatchDouble = true;
    });
  }

  void _horseSpeed() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🐎 Tốc độ kích hoạt!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _monkeyTrick() {
    setState(() {
      _monkeyTrickActive = true;
      _monkeyTrickInitiator = currentPlayer;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🐵 ${currentPlayer.name} kích hoạt Lừa đảo! Mỗi người lật 1 thẻ. Nếu giống nhau, ${currentPlayer.name} nhận nửa điểm.',
        ),
        backgroundColor: Colors.brown,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _switchToOpponentForMonkeyTrick() {
    setState(() {
      currentPlayer = currentPlayer == player1 ? player2 : player1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🐵 Lượt của ${currentPlayer.name} - Lật 1 thẻ!'),
        backgroundColor: Colors.brown.withOpacity(0.8),
        duration: Duration(seconds: 2),
      ),
    );

    // Nếu là AI, tự động lật thẻ
    if (widget.vsAI && currentPlayer.isAI) {
      Future.delayed(Duration(milliseconds: 1500), () {
        _aiMonkeyTrickFlip();
      });
    } else {
      canFlip = true;
    }
  }

  void _aiMonkeyTrickFlip() {
    List<int> availableIndices = [];
    for (int i = 0; i < cards.length; i++) {
      if (!cards[i].isFlipped && !cards[i].isMatched) {
        availableIndices.add(i);
      }
    }

    if (availableIndices.isNotEmpty) {
      availableIndices.shuffle();
      int cardIndex = availableIndices[0];
      flipCard(cardIndex);
    }
  }

  void _checkMonkeyTrickMatch() {
    int first = flippedIndices[0];
    int second = flippedIndices[1];

    if (cards[first].name == cards[second].name) {
      // Ghép đúng - người kích hoạt nhận nửa điểm
      AudioManager.playMatch();

      int halfPoints = 5; // Nửa của 10 điểm bình thường

      setState(() {
        cards[first].isMatched = true;
        cards[second].isMatched = true;
        _monkeyTrickInitiator!.addCard(cards[first].name);
        _monkeyTrickInitiator!.addCard(cards[second].name);
        _monkeyTrickInitiator!.score += halfPoints;
        // Không nhận energy khi dùng monkey trick
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🐵 ${_monkeyTrickInitiator!.name} ghép đúng! Nhận $halfPoints điểm (nửa điểm)',
          ),
          backgroundColor: Colors.green,
        ),
      );

      // Trigger particle effect
      setState(() {
        _particleCards = [first, second];
      });

      Future.delayed(Duration(milliseconds: 1500), () {
        setState(() {
          _particleCards.clear();
        });
      });
    } else {
      // Ghép sai - không ai được điểm
      AudioManager.playMatchFail();
      setState(() {
        cards[first].isFlipped = false;
        cards[second].isFlipped = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🐵 Ghép sai! Không ai được điểm.'),
          backgroundColor: Colors.red,
        ),
      );
    }

    // Reset monkey trick mode và kết thúc lượt của người kích hoạt
    setState(() {
      flippedIndices.clear();
      isChecking = false;
      canFlip = true;
      _monkeyTrickActive = false;
      currentPlayer = _monkeyTrickInitiator == player1
          ? player2
          : player1; // Chuyển lượt
      _monkeyTrickInitiator = null;
    });

    if (_checkGameEnd()) {
      _showGameEndDialog();
      return;
    }

    // Nếu là AI, tự động chơi
    if (widget.vsAI && currentPlayer.isAI && !_checkGameEnd()) {
      Future.delayed(Duration(milliseconds: 1500), () {
        _aiTurn();
      });
    }
  }

  void _dogBlock() {
    Player opponent = currentPlayer == player1 ? player2 : player1;
    if (opponent.activeSkills.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Chọn kỹ năng cần chặn'),
          content: Container(
            width: 300,
            height: 200,
            child: ListView.builder(
              itemCount: opponent.activeSkills.length,
              itemBuilder: (context, index) {
                String skill = opponent.activeSkills[index];
                var zodiacData = ZodiacData.zodiacs.firstWhere(
                  (z) => z['name'] == skill,
                );
                return ListTile(
                  leading: Text(
                    zodiacData['emoji']!,
                    style: TextStyle(fontSize: 24),
                  ),
                  title: Text(zodiacData['skill']!),
                  onTap: () {
                    opponent.blockedSkills[skill] = 3;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '🐕 Chặn kỹ năng ${zodiacData['emoji']} ${zodiacData['skill']} trong 3 lượt!',
                        ),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      );
    }
  }

  void _pigBlessing() {
    setState(() {
      nextMatchDouble = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🐷 Lần lật tiếp theo nếu đúng sẽ gấp đôi điểm!'),
        backgroundColor: Colors.pink,
      ),
    );
  }

  void _updateShieldStatus() {
    // Kiểm tra shield của player1
    if (player1.isShielded) {
      player1.shieldTurnsLeft--;
      if (player1.shieldTurnsLeft <= 0) {
        player1.isShielded = false;
        player1.shieldTurnsLeft = 0;
        player1.score += 20; // Thưởng 20 điểm nếu shield hết hạn tự nhiên
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🛡️ ${player1.name} shield expired! +20 points'),
            backgroundColor: Colors.blue,
          ),
        );
      }
    }

    // Kiểm tra shield của player2
    if (player2.isShielded) {
      player2.shieldTurnsLeft--;
      if (player2.shieldTurnsLeft <= 0) {
        player2.isShielded = false;
        player2.shieldTurnsLeft = 0;
        player2.score += 20; // Thưởng 20 điểm nếu shield hết hạn tự nhiên
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🛡️ ${player2.name} shield expired! +20 points'),
            backgroundColor: Colors.blue,
          ),
        );
      }
    }

    // Cập nhật blocked skills
    List<String> expiredBlocks1 = [];
    for (String skill in player1.blockedSkills.keys) {
      player1.blockedSkills[skill] = player1.blockedSkills[skill]! - 1;
      if (player1.blockedSkills[skill]! <= 0) {
        expiredBlocks1.add(skill);
      }
    }
    for (String skill in expiredBlocks1) {
      player1.blockedSkills.remove(skill);
    }

    List<String> expiredBlocks2 = [];
    for (String skill in player2.blockedSkills.keys) {
      player2.blockedSkills[skill] = player2.blockedSkills[skill]! - 1;
      if (player2.blockedSkills[skill]! <= 0) {
        expiredBlocks2.add(skill);
      }
    }
    for (String skill in expiredBlocks2) {
      player2.blockedSkills.remove(skill);
    }
  }

  void _showSkillBlocked() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Skill blocked by Shield! 🛡️'),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.orange,
      ),
    );
  }

  bool _checkGameEnd() {
    return cards.every((card) => card.isMatched);
  }

  void _showGameEndDialog() async {
    Player winner = player1.score > player2.score ? player1 : player2;

    // Logic âm thanh theo yêu cầu
    if (widget.vsAI) {
      // Đấu với AI: chỉ phát victory khi người chơi thắng, lose khi thua
      if (winner == player1) {
        AudioManager.playVictory();
      } else {
        AudioManager.playLose();
      }
    } else {
      // Đấu với người: luôn phát victory khi game kết thúc
      AudioManager.playVictory();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🎉 Kết Thúc Trận! 🎉'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Người Thắng: ${winner.name}'),
            SizedBox(height: 10),
            Text('${player1.name}: ${player1.score} điểm'),
            Text('${player2.name}: ${player2.score} điểm'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              AudioManager.playButtonPress();
              Navigator.pop(context);
              Navigator.pop(context, {
                'player1Name': player1.name,
                'player1Score': player1.score,
                'player2Name': player2.name,
                'player2Score': player2.score,
                'winner': winner.name,
              });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Zodiac Duel'),
        backgroundColor: ZodiacTheme.primaryRed,
        foregroundColor: ZodiacTheme.primaryGold,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => _showExitConfirmation(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: ElementSystem.getElementGradient(activeElement),
        ),
        child: Column(
          children: [
            // Player Stats
            Container(
              margin: EdgeInsets.all(10),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildPlayerCard(player1),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    decoration: BoxDecoration(
                      color: ZodiacTheme.primaryRed,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: ZodiacTheme.primaryRed.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      'VS',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  _buildPlayerCard(player2),
                ],
              ),
            ),

            // Current Turn
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: ZodiacTheme.cardGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: ZodiacTheme.primaryGold.withOpacity(0.3),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
                border: Border.all(color: ZodiacTheme.bronze, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _handleDevModeClick,
                    child: Icon(
                      Icons.person,
                      color: devModeActive ? Colors.red : Colors.deepPurple,
                      size: devModeActive ? 28 : 24,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    '${currentPlayer.name}\'s Turn',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ZodiacTheme.textPrimary,
                    ),
                  ),
                  if (devModeActive)
                    Text(
                      ' [DEV]',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (currentPlayer.skipNextTurn) ...[
                    SizedBox(width: 10),
                    Text('🐍', style: TextStyle(fontSize: 16)),
                  ],
                  if (currentPlayer.isShielded) ...[
                    SizedBox(width: 10),
                    Text('🛡️', style: TextStyle(fontSize: 16)),
                  ],
                  if (currentPlayer.isGuarded) ...[
                    SizedBox(width: 10),
                    Text('🛡️', style: TextStyle(fontSize: 16)),
                  ],
                ],
              ),
            ),

            // Game Grid
            Expanded(
              flex: 2,
              child: GridView.builder(
                padding: EdgeInsets.all(10),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5,
                ),
                itemCount: cards.length,
                itemBuilder: (context, index) {
                  Widget cardWidget = GestureDetector(
                    onTap: () => flipCard(index),
                    child: AnimatedBuilder(
                      animation: _cardFlipController,
                      builder: (context, child) {
                        bool isFlipping = _flippingCardIndex == index;
                        double flipValue = isFlipping
                            ? _cardFlipController.value
                            : 0.0;

                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(flipValue * 3.14159),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 200),
                            decoration:
                                cards[index].isFlipped ||
                                    cards[index].isMatched ||
                                    showAllCards
                                ? ZodiacTheme.gameCardDecoration
                                : ZodiacTheme.gameCardBackDecoration,
                            child: Stack(
                              children: [
                                Center(
                                  child:
                                      cards[index].isFlipped ||
                                          cards[index].isMatched ||
                                          showAllCards ||
                                          devModeActive
                                      ? Text(
                                          cards[index].emoji,
                                          style: TextStyle(fontSize: 20),
                                        )
                                      : Icon(
                                          Icons.help_outline,
                                          size: 20,
                                          color: ZodiacTheme.primaryGold,
                                        ),
                                ),
                                if (cards[index].isFlipped ||
                                    cards[index].isMatched ||
                                    showAllCards ||
                                    devModeActive)
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color:
                                            ElementSystem
                                                .elementColors[ElementSystem
                                                .zodiacElements[cards[index]
                                                .name]]!,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        ElementSystem.elementIcons[ElementSystem
                                            .zodiacElements[cards[index]
                                            .name]]!,
                                        size: 10,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ).animate().scale(
                          delay: Duration(milliseconds: index * 30),
                          duration: 400.ms,
                        );
                      },
                    ),
                  );

                  // Add particle effect if this card was just matched
                  if (_particleCards.contains(index)) {
                    return ParticleEffects.matchSuccess(cardWidget);
                  }

                  return cardWidget;
                },
              ),
            ),

            // Dev Panel (chỉ hiện khi dev mode bật)
            if (devModeActive)
              Container(
                height: 80,
                margin: EdgeInsets.all(10),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red[50]!, Colors.red[100]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.red, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      '🔧 DEV CONTROLS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: _showAddSkillDialog,
                          child: Text(
                            '+ Skill',
                            style: TextStyle(fontSize: 10),
                          ),
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(60, 30),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _showSetEnergyDialog,
                          child: Text(
                            '⚡ Energy',
                            style: TextStyle(fontSize: 10),
                          ),
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(60, 30),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _triggerRandomEvent,
                          child: Text(
                            '🎲 Event',
                            style: TextStyle(fontSize: 10),
                          ),
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(60, 30),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            // Skills Panel
            Container(
              height: 120,
              margin: EdgeInsets.all(10),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.95),
                    Colors.white.withOpacity(0.8),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    widget.vsAI
                        ? 'Your Skills:'
                        : '${currentPlayer.name} Skills:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: currentPlayer.activeSkills.length,
                      itemBuilder: (context, index) {
                        String skill = currentPlayer.activeSkills[index];
                        var zodiacData = ZodiacData.zodiacs.firstWhere(
                          (z) => z['name'] == skill,
                        );
                        bool canUse =
                            !currentPlayer.isAI &&
                            canFlip &&
                            currentPlayer.canUseSkill(skill);
                        double cost = currentPlayer.getSkillCost(skill);
                        return GestureDetector(
                          onTap: canUse ? () => useSkill(skill) : null,
                          child: Container(
                            width: 80,
                            margin: EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: canUse
                                    ? [Colors.green[100]!, Colors.green[50]!]
                                    : [Colors.grey[300]!, Colors.grey[200]!],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: canUse ? Colors.green : Colors.grey,
                                width: canUse ? 2 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (canUse ? Colors.green : Colors.grey)
                                      .withOpacity(0.3),
                                  blurRadius: canUse ? 8 : 4,
                                  offset: Offset(0, canUse ? 4 : 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  zodiacData['emoji']!,
                                  style: TextStyle(fontSize: 20),
                                ),
                                Text(
                                  zodiacData['skill']!,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '⚡${cost.toInt()}',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: Colors.blue,
                                  ),
                                ),
                                Text(
                                  'x${currentPlayer.collection[skill]}',
                                  style: TextStyle(fontSize: 8),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerCard(Player player) {
    Map<String, int> elementPairs = _getElementPairs(player.collection);
    bool isActive = currentPlayer == player;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? [Colors.green[100]!, Colors.green[50]!]
              : [Colors.grey[100]!, Colors.grey[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isActive ? Colors.green : Colors.grey[400]!,
          width: isActive ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isActive ? Colors.green : Colors.grey).withOpacity(0.3),
            blurRadius: isActive ? 12 : 8,
            offset: Offset(0, isActive ? 6 : 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            player.name,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          Text('Score: ${player.score}', style: TextStyle(fontSize: 11)),
          Text(
            'Energy: ⚡${player.energy.toStringAsFixed(1)}',
            style: TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
          Text(
            'Cards: ${player.collection.values.fold(0, (a, b) => a + b)}',
            style: TextStyle(fontSize: 11),
          ),
          SizedBox(height: 4),
          // Hiển thị cặp nguyên tố
          SizedBox(height: 2),
          elementPairs.isNotEmpty
              ? Wrap(
                  spacing: 3,
                  runSpacing: 2,
                  children: elementPairs.entries.map((entry) {
                    Color color = ElementSystem.elementColors[entry.key]!;
                    bool isActive = activeElement == entry.key;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isActive
                            ? color.withOpacity(0.8)
                            : color.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: color,
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        '${ElementSystem.elementNames[entry.key]}: ${entry.value}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isActive ? Colors.white : color,
                        ),
                      ),
                    );
                  }).toList(),
                )
              : Text(
                  'Chưa có nguyên tố',
                  style: TextStyle(fontSize: 9, color: Colors.grey),
                ),
          if (player.isShielded)
            Text(
              '🛡️${player.shieldTurnsLeft}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          if (player.isGuarded) Text('🛡️', style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Map<String, int> _getElementPairs(Map<String, int> collection) {
    Map<String, int> elementCounts = {};

    // Đếm tổng số thẻ theo từng nguyên tố
    for (String zodiac in collection.keys) {
      String element = ElementSystem.zodiacElements[zodiac]!;
      elementCounts[element] =
          (elementCounts[element] ?? 0) + collection[zodiac]!;
    }

    // Chỉ giữ lại những nguyên tố có ít nhất 2 thẻ (1 cặp)
    Map<String, int> elementPairs = {};
    for (String element in elementCounts.keys) {
      if (elementCounts[element]! >= 2) {
        elementPairs[element] = elementCounts[element]! ~/ 2;
      }
    }

    return elementPairs;
  }

  void _handleDevModeClick() {
    devModeClicks++;
    if (devModeClicks >= 5) {
      setState(() {
        devModeActive = !devModeActive;
        devModeClicks = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            devModeActive
                ? '🔧 Dev Mode ON - All cards visible!'
                : '🔧 Dev Mode OFF',
          ),
          duration: Duration(seconds: 2),
          backgroundColor: devModeActive ? Colors.red : Colors.grey,
        ),
      );
    }
  }

  void _showAddSkillDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Skill'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Chọn người chơi:'),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showSkillList(player1);
                    },
                    child: Text(player1.name),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showSkillList(player2);
                    },
                    child: Text(player2.name),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSkillList(Player player) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Skill for ${player.name}'),
        content: Container(
          width: 300,
          height: 400,
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
            ),
            itemCount: ZodiacData.zodiacs.length,
            itemBuilder: (context, index) {
              var zodiac = ZodiacData.zodiacs[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    player.addCard(zodiac['name']!);
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Added ${zodiac['name']} to ${player.name}',
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(zodiac['emoji']!, style: TextStyle(fontSize: 20)),
                      Text(zodiac['name']!, style: TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSetEnergyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Energy'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Chọn người chơi:'),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEnergyInput(player1);
                    },
                    child: Text(
                      '${player1.name}\n⚡${player1.energy.toStringAsFixed(1)}',
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEnergyInput(player2);
                    },
                    child: Text(
                      '${player2.name}\n⚡${player2.energy.toStringAsFixed(1)}',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEnergyInput(Player player) {
    TextEditingController controller = TextEditingController(
      text: player.energy.toString(),
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Energy for ${player.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Energy Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              double? newEnergy = double.tryParse(controller.text);
              if (newEnergy != null) {
                setState(() {
                  player.energy = newEnergy;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Set ${player.name} energy to ⚡${newEnergy.toStringAsFixed(1)}',
                    ),
                  ),
                );
              }
            },
            child: Text('Set'),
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
  void dispose() {
    alertTimer?.cancel();
    _skillController.dispose();
    _cardFlipController.dispose();
    // Không dừng nhạc nền và ambient khi quay về home
    super.dispose();
  }
}
