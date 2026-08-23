import 'package:flutter/material.dart';

class AppColors {
  // "Hero" - asosiy qora karta foni (rasmdagi uslub)
  static const heroDark = Color(0xFF19191C);
  static const heroDarkText = Color(0xFFF5F5F7);

  // Pastel binafsha (statistikalar uchun)
  static const pastelPurple = Color(0xFFE9E4FB);
  static const pastelPurpleText = Color(0xFF5B4EC9);

  // Pastel mint (ombor/material uchun)
  static const pastelMint = Color(0xFFDEF3E7);
  static const pastelMintText = Color(0xFF1E8A5F);

  // Pastel shaftoli (ogohlantirish/eslatma uchun)
  static const pastelPeach = Color(0xFFFBEAD9);
  static const pastelPeachText = Color(0xFFB05B22);

  // Pastel pushti (guruh ishi kabi alohida turlar uchun)
  static const pastelPink = Color(0xFFFBE3EE);
  static const pastelPinkText = Color(0xFFB23A6E);

  static const accent = Color(0xFF4B3FBF); // tugmalar uchun asosiy indigo rang

  // Sof daromad "hero" kartasi uchun chiroyli yashil
  static const profitGreen = Color(0xFF1E7A5F);
  static const profitGreenText = Color(0xFFF2FBF7);
  static const lossRed = Color(0xFF7A2E2E);
}

class AppTheme {
  static ThemeData light = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    colorSchemeSeed: AppColors.accent,
    scaffoldBackgroundColor: const Color(0xFFF3F2F7),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.pastelPurple,
    ),
  );

  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorSchemeSeed: AppColors.accent,
    scaffoldBackgroundColor: const Color(0xFF121214),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF1E1F23),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1E1F23),
      indicatorColor: AppColors.pastelPurple.withOpacity(0.25),
    ),
  );
}
