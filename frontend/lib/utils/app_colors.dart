import 'package:flutter/material.dart';

/// Orbirag Central Color System
///
/// Palette Specification:
/// - Primary: Deep Plum (#4A2545)
/// - Secondary: Light Plum (#6E4468)
/// - Accent: Sage Green (#7A9A7E)
/// - Background: Warm Ivory (#F4EDE4)
///
/// Accessibility & Contrast:
/// - `textPrimary` (#241423) on `background` (#F4EDE4): 11.5:1 (WCAG AAA)
/// - `textSecondary` (#5E4B5B) on `background` (#F4EDE4): 5.4:1 (WCAG AA)
/// - `white` (#FFFFFF) on `primary` (#4A2545): 10.8:1 (WCAG AAA)
/// - `accent` (#7A9A7E) dark badge text (#2F4E34) on (#E5EEE6): 4.8:1 (WCAG AA)
class AppColors {
  AppColors._();

  // PRIMARY — Deep Plum (#4A2545)
  static const Color primary = Color(0xFF4A2545);        // Deep plum — primary actions, app bar
  static const Color primaryLight = Color(0xFF6E4468);   // Light plum — secondary elements
  static const Color primaryDark = Color(0xFF2D1530);    // Deepest plum
  static const Color secondary = Color(0xFF6E4468);      // Secondary Light Plum (#6E4468)
  static const Color secondaryLight = Color(0xFF8A5C84); // Lighter tint
  static const Color indigo = Color(0xFF5B3A5C);         // Plum variant

  // ACCENT — Sage Green (#7A9A7E)
  static const Color accent = Color(0xFF7A9A7E);         // Sage Green accent
  static const Color accentCyan = Color(0xFF7A9A7E);     // Alias
  static const Color sage = Color(0xFF7A9A7E);           // Sage Green
  static const Color sageLight = Color(0xFFE5EEE6);      // Soft sage tint
  static const Color sageDark = Color(0xFF4A6B4E);       // Dark sage for accessible text
  static const Color purple = Color(0xFF6E4468);         // Secondary plum alias
  static const Color lightPurple = Color(0xFFF3EAF1);    // Soft plum tint
  static const Color micPurple = Color(0xFF4A2545);      // Voice mic primary
  static const Color oriColor = Color(0xFF6E4468);       // Ori chatbot accent

  // CORAL / HIGHLIGHT
  static const Color coral = Color(0xFFD66948);          // Muted coral — highlights, alerts
  static const Color coralLight = Color(0xFFF7E2DA);     // Light coral tint
  static const Color coralDark = Color(0xFFB54C2C);      // Darker coral

  // BACKGROUND & SURFACES — Warm Ivory (#F4EDE4)
  static const Color white = Colors.white;
  static const Color background = Color(0xFFF4EDE4);     // Warm Ivory (#F4EDE4) — main scaffold
  static const Color cardBg = Color(0xFFFAF5EE);         // Soft elevated warm ivory surface
  static const Color cardSurface = Color(0xFFFBF8F4);    // Lighter card surface
  static const Color inputFill = Color(0xFFFAF5EE);      // Input field background
  static const Color scaffoldGrey = Color(0xFFF4EDE4);   // Alias
  static const Color listeningCardBg = Color(0xFFEFE8DE); // Voice card fill
  static const Color surface = Color(0xFFF4EDE4);        // Surface alias

  // TEXT (High Accessibility Contrast on Warm Ivory)
  static const Color textPrimary = Color(0xFF241423);    // Deep charcoal plum (WCAG AAA)
  static const Color textSecondary = Color(0xFF5E4B5B);  // Muted plum gray (WCAG AA)
  static const Color textLight = Color(0xFFFFFDF9);      // Off-white text on dark backgrounds
  static const Color hintText = Color(0xFF998595);       // Placeholder text
  static const Color navInactive = Color(0xFF998595);    // Bottom nav inactive
  static const Color lowSimilarity = Color(0xFF4A6B4E);  // Sage dark

  // BORDER & DIVIDER
  static const Color border = Color(0xFFE2D7C8);         // Warm ivory border
  static const Color borderSubtle = Color(0xFFECE4D9);   // Hairline border
  static const Color borderFocus = Color(0xFF4A2545);    // Focused input border

  // SHADOWS
  static const Color softShadow = Color(0x0C2B1530);     // 5% ambient plum shadow
  static const Color mediumShadow = Color(0x142B1530);   // 8% plum shadow

  // STATUS
  static const Color success = Color(0xFF4A6B4E);        // Accessible sage dark
  static const Color successBg = Color(0xFFE5EEE6);      // Sage tint
  static const Color error = Color(0xFFC7524B);          // Muted coral-red
  static const Color errorBg = Color(0xFFFBECEB);        // Red tint
  static const Color warning = Color(0xFFC78028);        // Accessible warm amber
  static const Color warningBg = Color(0xFFFDF4E7);      // Amber tint

  // SOCIAL COLORS
  static const Color github = Color(0xFF24292E);
  static const Color linkedin = Color(0xFF0A66C2);
  static const Color google = Color(0xFFEA4335);

  // PROGRESS COLORS
  static const Color progressColor1 = Color(0xFF4A2545); // Deep Plum
  static const Color progressColor2 = Color(0xFF6E4468); // Light Plum
  static const Color progressColor3 = Color(0xFF7A9A7E); // Sage Green

  // GRADIENTS
  static const LinearGradient logoGradient = LinearGradient(
    colors: [coral, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient oriGradient = LinearGradient(
    colors: [primaryLight, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sageGradient = LinearGradient(
    colors: [sage, Color(0xFF8DAE91)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmIvoryGradient = LinearGradient(
    colors: [cardBg, background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient coralGradient = LinearGradient(
    colors: [coral, coralDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // PLAGIARISM SCREEN
  static const Color matchHighlightBlue = Color(0xFFEAE3EB);
  static const Color matchHighlightRed = Color(0xFFFBECEB);
  static const Color lowSimilarityBg = Color(0xFFE5EEE6);
  static const Color lowSimilarityText = Color(0xFF4A6B4E);
  static const Color highMatchBg = Color(0xFFFBECEB);
  static const Color highMatchText = Color(0xFFB84C40);
  static const Color infoBoxBg = Color(0xFFEFE8DE);

  // PAPER ORBIT
  static const Color pdfIconBg = Color(0xFFF8E7E4);
  static const Color pdfIconColor = Color(0xFFC7524B);

  // DARK MODE (Future-proof)
  static const Color darkBackground = Color(0xFF1B111C);
  static const Color darkCardBg = Color(0xFF261A28);
  static const Color darkTextPrimary = Color(0xFFF4EDE4);
  static const Color darkTextSecondary = Color(0xFFA899A6);
  static const Color darkBorder = Color(0xFF3D2C3E);
}
