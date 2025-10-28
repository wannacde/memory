import 'package:flutter/material.dart';

class ElementSystem {
  static const Map<String, String> zodiacElements = {
    'rat': 'water',
    'ox': 'earth', 
    'tiger': 'wood',
    'rabbit': 'wood',
    'dragon': 'earth',
    'snake': 'fire',
    'horse': 'fire',
    'goat': 'earth',
    'monkey': 'metal',
    'rooster': 'metal',
    'dog': 'earth',
    'pig': 'water',
  };

  static const Map<String, Color> elementColors = {
    'water': Color(0xFF2196F3), // Blue
    'wood': Color(0xFF4CAF50),  // Green
    'fire': Color(0xFFF44336),  // Red
    'earth': Color(0xFF795548), // Brown
    'metal': Color(0xFF9E9E9E), // Grey
  };

  static const Map<String, String> elementNames = {
    'water': 'Thủy',
    'wood': 'Mộc', 
    'fire': 'Hỏa',
    'earth': 'Thổ',
    'metal': 'Kim',
  };

  // Ngũ hành tương khắc: Water > Fire > Metal > Wood > Earth > Water
  static const Map<String, String> elementCounters = {
    'water': 'fire',   // Thủy khắc Hỏa
    'fire': 'metal',   // Hỏa khắc Kim
    'metal': 'wood',   // Kim khắc Mộc
    'wood': 'earth',   // Mộc khắc Thổ
    'earth': 'water',  // Thổ khắc Thủy
  };

  static String? checkElementActivation(Map<String, int> collection) {
    Map<String, int> elementCount = {};
    
    for (String zodiac in collection.keys) {
      if (collection[zodiac]! >= 2) { // Có ít nhất 1 cặp
        String element = zodiacElements[zodiac]!;
        elementCount[element] = (elementCount[element] ?? 0) + (collection[zodiac]! ~/ 2);
      }
    }
    
    // Tìm element có nhiều cặp nhất và >= 2 cặp
    String? activeElement;
    int maxPairs = 0;
    
    for (String element in elementCount.keys) {
      if (elementCount[element]! >= 2 && elementCount[element]! > maxPairs) {
        maxPairs = elementCount[element]!;
        activeElement = element;
      }
    }
    
    return activeElement;
  }

  static String? checkElementChange(String? currentElement, String newZodiac, Map<String, int> collection) {
    String newElement = zodiacElements[newZodiac]!;
    
    // Nếu chưa có element nào active
    if (currentElement == null) {
      // Kiểm tra xem element mới có ít nhất 2 cặp không
      int pairCount = 0;
      for (String zodiac in collection.keys) {
        if (zodiacElements[zodiac] == newElement && collection[zodiac]! >= 2) {
          pairCount += collection[zodiac]! ~/ 2;
        }
      }
      return pairCount >= 2 ? newElement : null;
    }
    
    // Nếu đã có element active, kiểm tra tương khắc
    if (elementCounters[newElement] == currentElement) {
      // Element mới khắc element hiện tại
      return newElement;
    }
    
    // Giữ nguyên element hiện tại
    return currentElement;
  }

  static bool isZodiacOfElement(String zodiac, String element) {
    return zodiacElements[zodiac] == element;
  }

  static const Map<String, IconData> elementIcons = {
    'water': Icons.water_drop,
    'wood': Icons.park,
    'fire': Icons.local_fire_department,
    'earth': Icons.terrain,
    'metal': Icons.hardware,
  };

  static LinearGradient getElementGradient(String? element) {
    if (element == null) {
      return LinearGradient(
        colors: [Colors.deepPurple[100]!, Colors.purple[100]!],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
    
    Color baseColor = elementColors[element]!;
    return LinearGradient(
      colors: [
        baseColor.withOpacity(0.3),
        baseColor.withOpacity(0.1),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }
}