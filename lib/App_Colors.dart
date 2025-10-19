import 'package:flutter/material.dart';

class AppColors {
  // Core Colors
  static const Color neutralColor1 = Color(0xFFEEEEEE);
  // static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color surfaceColor = Color(0xFFFFFFFF);
//  static const Color primaryColor = Color(0xFF6366F1);
  static const Color primaryLightColor = Color(0xFF818CF8);
  static const Color primaryDarkColor = Color(0xFF4F46E5);
 // static const Color accentColor = Color(0xFF06B6D4);
//  static const Color secondaryColor = Color(0xFF64748B);
 // static const Color textColor = Color(0xFF0F172A);
  //static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color mutedTextColor = Color(0xFF94A3B8);
  static const Color borderColor = Color(0xFFE2E8F0);
  //static const Color errorColor = Color(0xFFEF4444);
  //static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  //static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  static const Color white = Color(0xFFFFFFFF);
  static const Color primaryColor = Color(0xFF2C3E50);
  static const Color secondaryColor = Color(0xFF455A64);
  static const Color accentColor = Color(0xFF009688);
  static const Color alternativeAccent = Color.fromARGB(255, 233, 182, 87);
  static const Color backgroundStart = Color(0xFFF5F5F5);
  static const Color backgroundEnd = Color(0xFFFFFFFF);
  static const Color textColor = Color(0xFF212121);
  static const Color secondaryTextColor = Color(0xFF757575);
  static const Color errorColor = Colors.redAccent;
  static const Color successColor = Colors.green;
  static const Color backgroundColor = Color(0xDDE9ECEC);
  static const Color lightBackgroundColor = Color(0xFFFFFFFF); // Blanc pur
  static const Color neutralColor = Color(0xFFEEEEEE);
static const Color hintTextColor = Color(0xFF94A3B8);

  // Card and UI Elements
  static const Color cardBackground = Color(0xFF1E2728);
  static const Color dividerColor = Color(0xFF37474F);
  static const Color shadowColor = Color(0xFF000000);

  // Gradients
  static const Gradient primaryGradient = LinearGradient(
    colors: [primaryColor, secondaryColor],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Gradient secondaryGradient = LinearGradient(
    colors: [backgroundStart, backgroundEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient accentGradient = LinearGradient(
    colors: [accentColor, alternativeAccent],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,


  );




  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFAFAFC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  

}


// Design System moderne

