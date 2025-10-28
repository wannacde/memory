import '../models/zodiac_card.dart';

class ZodiacData {
  static const List<Map<String, String>> zodiacs = [
    {'name': 'rat', 'emoji': '🐭', 'skill': 'Cướp', 'desc': 'Cướp ngẫu nhiên 1 cặp thẻ và kỹ năng của đối thủ'},
    {'name': 'ox', 'emoji': '🐂', 'skill': 'Khiên', 'desc': 'Bảo vệ khỏi đòn tấn công tiếp theo trong 3 lượt'},
    {'name': 'tiger', 'emoji': '🐅', 'skill': 'Tấn Công', 'desc': 'Phá hủy ngẫu nhiên 1 kỹ năng của đối thủ'},
    {'name': 'rabbit', 'emoji': '🐰', 'skill': 'May Mắn', 'desc': 'Hiện 2 thẻ ngẫu nhiên trong 2 giây'},
    {'name': 'dragon', 'emoji': '🐉', 'skill': 'Phá Hủy', 'desc': 'Loại bỏ 1 cặp thẻ chưa lật trên bàn'},
    {'name': 'snake', 'emoji': '🐍', 'skill': 'Độc', 'desc': 'Đối thủ bị mất lượt tiếp theo'},
    {'name': 'horse', 'emoji': '🐎', 'skill': 'Tốc Độ', 'desc': 'Được lật thêm 1 lần, nếu đúng tiếp tục lật'},
    {'name': 'goat', 'emoji': '🐐', 'skill': 'Hút Năng Lượng', 'desc': 'Hút 2 năng lượng từ đối thủ'},
    {'name': 'monkey', 'emoji': '🐵', 'skill': 'Lừa Đảo', 'desc': 'Cả hai người chỉ lật 1 thẻ, nếu đúng nhận nửa điểm'},
    {'name': 'rooster', 'emoji': '🐓', 'skill': 'Cảnh Báo', 'desc': 'Xem tất cả thẻ trong 3 giây'},
    {'name': 'dog', 'emoji': '🐕', 'skill': 'Chặn', 'desc': 'Chọn 1 kỹ năng của đối thủ và chặn trong 3 lượt'},
    {'name': 'pig', 'emoji': '🐷', 'skill': 'Thịnh Vượng', 'desc': 'Lần lật tiếp theo nếu đúng sẽ gấp đôi điểm'},
  ];

  static List<ZodiacCard> generateDeck() {
    List<ZodiacCard> deck = [];
    for (var zodiac in zodiacs) {
      // Mỗi con giáp có 4 thẻ
      for (int i = 0; i < 4; i++) {
        deck.add(ZodiacCard(
          name: zodiac['name']!,
          emoji: zodiac['emoji']!,
          skill: zodiac['skill']!,
          description: zodiac['desc']!,
        ));
      }
    }
    deck.shuffle();
    return deck;
  }
}