import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Màu sắc vui nhộn
  static const Color primaryColor = Color(0xFFFFB74D); // Cam vàng
  static const Color secondaryColor = Color(0xFF4FC3F7); // Xanh lơ
  static const Color backgroundColor = Color(0xFFFFF9C4); // Vàng nhạt
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFEF9A9A); // Đỏ nhạt

  // Font chữ vui nhộn (Bạn cần thêm vào pubspec.yaml)
  static TextStyle get bubblyTextStyle =>
      GoogleFonts.fredoka(fontSize: 24, color: Colors.black87);

  static TextStyle get headingTextStyle => GoogleFonts.baloo2(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );

  // Kiểu nút bấm kẹo gấu
  static ButtonStyle get candyButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: Colors.white,
    elevation: 5,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
    textStyle: GoogleFonts.baloo2(fontSize: 18, fontWeight: FontWeight.bold),
  );
}
