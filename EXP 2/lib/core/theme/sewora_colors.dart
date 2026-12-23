import 'package:material_ui/material_ui.dart';

/// Brand color tokens for SEWORA.
class SeworaColors {
  SeworaColors._();

  static const Color primaryCoralPink = Color(0xFFFF6685);
  static const Color primaryCoralDark = Color(0xFFE64B6C);
  static const Color secondaryLavender = Color(0xFFA78BFA);
  static const Color accentPeach = Color(0xFFFFC99A);
  static const Color backgroundCream = Color(0xFFFFF8F3);
  static const Color textDeepPurple = Color(0xFF34263F);
  static const Color textMutedPurple = Color(0xFF6B5B78);
  static const Color white = Color(0xFFFFFFFF);
  static const Color borderSoft = Color(0xFFF0E4DC);
  static const Color successGreen = Color(0xFF16A34A);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color errorRed = Color(0xFFDC2626);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [primaryCoralPink, secondaryLavender],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmHeroGradient = LinearGradient(
    colors: [Color(0xFFFFF8F3), Color(0xFFFFECE3), Color(0xFFF5EEFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient ctaGradient = LinearGradient(
    colors: [Color(0xFFFF6685), Color(0xFFA78BFA)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
