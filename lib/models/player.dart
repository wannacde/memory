class Player {
  final String name;
  final bool isAI;
  Map<String, int> collection = {};
  List<String> activeSkills = [];
  int score = 0;
  double energy = 0.0;
  bool isShielded = false;
  bool isGuarded = false;
  bool skipNextTurn = false;
  int shieldTurnsLeft = 0;
  Map<String, int> blockedSkills = {}; // skill -> turns left
  bool monkeyTrickActive = false;

  Player({required this.name, this.isAI = false});

  void addCard(String zodiac) {
    collection[zodiac] = (collection[zodiac] ?? 0) + 1;
    if (collection[zodiac]! >= 2 && !activeSkills.contains(zodiac)) {
      activeSkills.add(zodiac);
    }
  }

  bool canUseSkill(String zodiac) {
    return activeSkills.contains(zodiac) &&
        (collection[zodiac] ?? 0) >= 2 &&
        canAffordSkill(zodiac) &&
        !blockedSkills.containsKey(zodiac);
  }

  void useSkill(String zodiac) {
    if (canUseSkill(zodiac)) {
      collection[zodiac] = collection[zodiac]! - 2;
      spendEnergy(getSkillCost(zodiac));
      if (collection[zodiac]! < 2) {
        activeSkills.remove(zodiac);
      }
    }
  }

  void reset() {
    collection.clear();
    activeSkills.clear();
    score = 0;
    energy = 0.0;
    isShielded = false;
    isGuarded = false;
    skipNextTurn = false;
    shieldTurnsLeft = 0;
    blockedSkills.clear();
    monkeyTrickActive = false;
  }

  void addEnergy(double amount) {
    energy += amount;
  }

  bool canAffordSkill(String zodiac) {
    return energy >= getSkillCost(zodiac);
  }

  void spendEnergy(double amount) {
    energy = (energy - amount).clamp(0.0, 999.0);
  }

  double getSkillCost(String zodiac) {
    const Map<String, double> costs = {
      'rabbit': 2.0, // May mắn - Yếu
      'rooster': 2.0, // Cảnh báo - Yếu
      'pig': 2.5, // Thịnh vượng - Yếu-Trung bình
      'goat': 3.0, // Hút năng lượng - Trung bình
      'snake': 3.0, // Độc - Trung bình
      'horse': 3.0, // Tốc độ - Trung bình
      'ox': 3.5, // Khiên - Trung bình-Mạnh
      'tiger': 3.5, // Tấn công - Trung bình-Mạnh
      'monkey': 4.0, // Lừa đảo - Mạnh
      'dog': 4.0, // Chặn - Mạnh
      'rat': 4.5, // Cướp - Mạnh-Rất mạnh
      'dragon': 5.0, // Phá hủy - Rất mạnh
    };
    return costs[zodiac] ?? 3.0;
  }
}
