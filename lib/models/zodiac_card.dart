class ZodiacCard {
  final String name;
  final String emoji;
  final String skill;
  final String description;
  bool isFlipped;
  bool isMatched;
  bool isCollected;

  ZodiacCard({
    required this.name,
    required this.emoji,
    required this.skill,
    required this.description,
    this.isFlipped = false,
    this.isMatched = false,
    this.isCollected = false,
  });
}

class ZodiacSkill {
  static const Map<String, Map<String, String>> skills = {
    'rat': {'name': 'Steal', 'desc': 'Steal 1 skill from opponent'},
    'ox': {'name': 'Shield', 'desc': 'Block next opponent skill'},
    'tiger': {'name': 'Attack', 'desc': 'Force opponent to discard 1 skill'},
    'rabbit': {'name': 'Luck', 'desc': 'Reveal 2 random cards'},
    'dragon': {'name': 'Destroy', 'desc': 'Remove 2 cards from board'},
    'snake': {'name': 'Poison', 'desc': 'Opponent loses next turn'},
    'horse': {'name': 'Speed', 'desc': 'Take extra turn'},
    'goat': {'name': 'Heal', 'desc': 'Recover 1 discarded card'},
    'monkey': {'name': 'Trick', 'desc': 'Swap 2 cards on board'},
    'rooster': {'name': 'Alert', 'desc': 'See all cards for 3 seconds'},
    'dog': {'name': 'Guard', 'desc': 'Protect all your cards'},
    'pig': {'name': 'Feast', 'desc': 'Draw 2 extra cards'},
  };
}
