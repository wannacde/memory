import 'package:flutter/material.dart';

class ZodiacTheme {
  // Màu chủ đạo theo phong cách Á Đông
  static const Color primaryRed = Color(0xFFD32F2F);      // Đỏ truyền thống
  static const Color primaryGold = Color(0xFFFFD700);     // Vàng hoàng gia
  static const Color darkRed = Color(0xFF8B0000);         // Đỏ đậm
  static const Color lightGold = Color(0xFFFFF8DC);       // Vàng nhạt
  static const Color crimson = Color(0xFFDC143C);         // Đỏ tươi
  static const Color bronze = Color(0xFFCD7F32);          // Đồng
  
  // Gradient chính cho background
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFFFFD700), // Vàng
      Color(0xFFFF6B35), // Cam đỏ
      Color(0xFFD32F2F), // Đỏ
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Gradient cho cards
  static const LinearGradient cardGradient = LinearGradient(
    colors: [
      Color(0xFFFFF8DC), // Vàng nhạt
      Color(0xFFFFE4B5), // Moccasin
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Gradient cho card back
  static const LinearGradient cardBackGradient = LinearGradient(
    colors: [
      Color(0xFFD32F2F), // Đỏ
      Color(0xFF8B0000), // Đỏ đậm
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Màu cho các elements
  static const Color textPrimary = Color(0xFF8B0000);     // Đỏ đậm cho text
  static const Color textSecondary = Color(0xFF654321);   // Nâu cho text phụ
  static const Color accent = Color(0xFFFF6B35);          // Cam đỏ accent
  static const Color success = Color(0xFF228B22);         // Xanh lá thành công
  static const Color warning = Color(0xFFFF8C00);         // Cam cảnh báo
  static const Color error = Color(0xFFB22222);           // Đỏ lỗi
  
  // AppBar theme
  static AppBarTheme get appBarTheme => AppBarTheme(
    backgroundColor: primaryRed,
    foregroundColor: primaryGold,
    elevation: 4,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: primaryGold,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  );
  
  // Button themes
  static ElevatedButtonThemeData get elevatedButtonTheme => ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryRed,
      foregroundColor: primaryGold,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
  
  // Card decoration
  static BoxDecoration get cardDecoration => BoxDecoration(
    gradient: cardGradient,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: 6,
        offset: Offset(0, 3),
      ),
    ],
    border: Border.all(
      color: bronze,
      width: 1,
    ),
  );
  
  // Game card decoration (flipped)
  static BoxDecoration get gameCardDecoration => BoxDecoration(
    gradient: cardGradient,
    borderRadius: BorderRadius.circular(8),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
    ],
    border: Border.all(
      color: primaryGold,
      width: 2,
    ),
  );
  
  // Game card back decoration (not flipped)
  static BoxDecoration get gameCardBackDecoration => BoxDecoration(
    gradient: cardBackGradient,
    borderRadius: BorderRadius.circular(8),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
    ],
    border: Border.all(
      color: primaryGold,
      width: 2,
    ),
  );
}