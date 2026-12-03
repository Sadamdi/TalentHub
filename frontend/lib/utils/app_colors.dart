import 'package:flutter/material.dart';

class AppColors {
  // Brand: deep indigo with a violet edge, on a cool off-white canvas
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryDark = Color(0xFF3730A3);
  static const Color secondary = Color(0xFF7C3AED);
  static const Color accent = Color(0xFFF59E0B);
  static const Color ink = Color(0xFF0F172A);
  static const Color background = Color(0xFFF5F6FA);
  static const Color surfaceTint = Color(0xFFEEF0FF);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textLight = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Status Colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Neutral Colors
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE6E8F0);

  // Shadow Colors (soft, tinted toward the brand instead of pure black)
  static const Color shadowLight = Color(0x0F1E1B4B);
  static const Color shadowMedium = Color(0x1A1E1B4B);
  static const Color shadowDark = Color(0x261E1B4B);

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkCard = Color(0xFF151B2E);
  static const Color darkSurface = Color(0xFF1E2640);
  static const Color darkBorder = Color(0xFF262F4A);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFFA5B0C7);
  static const Color darkTextLight = Color(0xFF7D89A3);
  static const Color darkShadowLight = Color(0x33000000);
  static const Color darkShadowMedium = Color(0x55000000);
  static const Color darkShadowDark = Color(0x77000000);

  // Job Category Colors
  static const Color designerColor = Color(0xFFDB2777);
  static const Color writerColor = Color(0xFF0891B2);
  static const Color financeColor = Color(0xFF16A34A);
  static const Color developerColor = Color(0xFF4F46E5);
  static const Color marketingColor = Color(0xFFEA580C);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4338CA), Color(0xFF6D28D9)],
  );

  static Color categoryColor(String category) {
    switch (category) {
      case 'designer':
        return designerColor;
      case 'writer':
        return writerColor;
      case 'finance':
        return financeColor;
      case 'marketing':
        return marketingColor;
      case 'developer':
        return developerColor;
      default:
        return secondary;
    }
  }

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'designer':
        return Icons.palette_outlined;
      case 'writer':
        return Icons.edit_note_rounded;
      case 'finance':
        return Icons.account_balance_wallet_outlined;
      case 'marketing':
        return Icons.campaign_outlined;
      case 'developer':
        return Icons.code_rounded;
      default:
        return Icons.work_outline_rounded;
    }
  }

  // Context-aware colors (will be used with theme provider)
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color getBackgroundColor(BuildContext context) =>
      isDark(context) ? darkBackground : background;

  static Color getCardColor(BuildContext context) =>
      isDark(context) ? darkCard : white;

  static Color getTextPrimaryColor(BuildContext context) =>
      isDark(context) ? darkTextPrimary : textPrimary;

  static Color getTextSecondaryColor(BuildContext context) =>
      isDark(context) ? darkTextSecondary : textSecondary;

  static Color getBorderColor(BuildContext context) =>
      isDark(context) ? darkBorder : border;

  static Color getShadowColor(BuildContext context) =>
      isDark(context) ? darkShadowLight : shadowLight;
}
