import 'dart:math';

class GameEvent {
  final String name;
  final String description;
  final String emoji;
  final Function effect;

  GameEvent({
    required this.name,
    required this.description,
    required this.emoji,
    required this.effect,
  });
}

class EventSystem {
  static final List<GameEvent> events = [
    GameEvent(
      name: 'Meteor Shower',
      description: 'Shuffle all unmatched cards on the board',
      emoji: '☄️',
      effect: (gameState) => gameState['shuffleBoard'](),
    ),
    GameEvent(
      name: 'Energy Surge',
      description: 'Both players gain +2 energy',
      emoji: '⚡',
      effect: (gameState) => gameState['energySurge'](),
    ),
    GameEvent(
      name: 'Memory Flash',
      description: 'Reveal all cards for 2 seconds',
      emoji: '🧠',
      effect: (gameState) => gameState['memoryFlash'](),
    ),
    GameEvent(
      name: 'Zodiac Blessing',
      description: 'Next matched pair gives double points',
      emoji: '🌟',
      effect: (gameState) => gameState['zodiacBlessing'](),
    ),
  ];

  static GameEvent getRandomEvent() {
    return events[Random().nextInt(events.length)];
  }

  static String getEventDescriptions() {
    String desc = '';
    for (var event in events) {
      desc += '${event.emoji} ${event.name}: ${event.description}\n';
    }
    return desc;
  }
}