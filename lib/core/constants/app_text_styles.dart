import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class AppTextStyles {
  static TextStyle headlineXL = GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  static TextStyle headlineLG = GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static TextStyle headlineMD = GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w500,
  );

  static TextStyle bodyLG = GoogleFonts.plusJakartaSans(
    fontSize: 16,
  );

  static TextStyle bodyMD = GoogleFonts.plusJakartaSans(
    fontSize: 14,
  );

  static TextStyle labelSM = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.5,
  );
}
