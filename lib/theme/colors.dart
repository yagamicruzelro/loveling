import 'package:flutter/material.dart';

class LovelingColors {
  // --- BLUE THEME (Ryo / Bandung) ---
  static const Color bluePrimary = Color(0xFF3B82F6);
  static const Color blueLightBg = Color(0xFFF0F6FF);
  static const Color blueDarkText = Color(0xFF1E293B);
  static const Color blueMuted = Color(0xFF64748B);
  static const Color blueCardBg = Color(0xFFFFFFFF);
  static const Color blueBorder = Color(0xFFD2E2F8);
  static const Color blueAccent = Color(0xFF60A5FA);
  static const Color blueGlow = Color(0xFF93C5FD);

  // --- PINK THEME (Naila / Cirebon) ---
  static const Color pinkPrimary = Color(0xFFEC4899);
  static const Color pinkLightBg = Color(0xFFFFF0F5);
  static const Color pinkDarkText = Color(0xFF371C22);
  static const Color pinkMuted = Color(0xFF8C6D75);
  static const Color pinkCardBg = Color(0xFFFFFFFF);
  static const Color pinkBorder = Color(0xFFFBCFE8);
  static const Color pinkAccent = Color(0xFFF472B6);
  static const Color pinkGlow = Color(0xFFFDA4D0);

  // --- INTIMATE/NAUGHTY THEME ---
  static const Color intimateBg = Color(0xFF1A0A1E);
  static const Color intimateCard = Color(0xFF2D1233);
  static const Color intimatePrimary = Color(0xFFE11D48);
  static const Color intimateAccent = Color(0xFFFF6B9D);
  static const Color intimateText = Color(0xFFFCE7F3);
  static const Color intimateMuted = Color(0xFF9D7CA0);
  static const Color intimateBorder = Color(0xFF4A1942);
  static const Color intimateGlow = Color(0xFFFF2D6F);

  // --- SHARED COLORS ---
  static const Color loveRed = Color(0xFFEF4444);
  static const Color gold = Color(0xFFFBBF24);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  // Gradients
  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFFF472B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient intimateGradient = LinearGradient(
    colors: [Color(0xFF1A0A1E), Color(0xFF3D1249), Color(0xFF1A0A1E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient fireGradient = LinearGradient(
    colors: [Color(0xFFE11D48), Color(0xFFFF6B9D), Color(0xFFFBBF24)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  static const LinearGradient loveGradient = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Static color accessors based on user role string ('ryo' or 'naila')
  static Color getPrimary(String role) =>
      role.toLowerCase() == 'ryo' ? bluePrimary : pinkPrimary;

  static Color getBackground(String role) =>
      role.toLowerCase() == 'ryo' ? blueLightBg : pinkLightBg;

  static Color getTextPrimary(String role) =>
      role.toLowerCase() == 'ryo' ? blueDarkText : pinkDarkText;

  static Color getTextMuted(String role) =>
      role.toLowerCase() == 'ryo' ? blueMuted : pinkMuted;

  static Color getCardBg(String role) =>
      role.toLowerCase() == 'ryo' ? blueCardBg : pinkCardBg;

  static Color getBorder(String role) =>
      role.toLowerCase() == 'ryo' ? blueBorder : pinkBorder;

  static Color getAccent(String role) =>
      role.toLowerCase() == 'ryo' ? blueAccent : pinkAccent;

  static Color getGlow(String role) =>
      role.toLowerCase() == 'ryo' ? blueGlow : pinkGlow;

  static LinearGradient getGradient(String role) =>
      role.toLowerCase() == 'ryo' ? blueGradient : pinkGradient;
}
