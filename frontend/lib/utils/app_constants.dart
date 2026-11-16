import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Static strings, route names and reusable text styles.
class AppConstants {
  AppConstants._();

  // Dynamic Host
  static String get _host {
    if (kIsWeb) return 'localhost';
    if (defaultTargetPlatform == TargetPlatform.android) return '10.0.2.2';
    return 'localhost';
  }

  // Chat backend (port 8000)
  static String get chatBaseUrl => 'http://$_host:8000/api';

  // Research backend (port 8001)
   static String get researchBaseUrl => 'http://$_host:8001/api';
  // iOS simulator / web:    use 'http://localhost:PORT/api'
  // Real phone (same Wi-Fi): use 'http://<your-pc-ip>:PORT/api'

  // Your other existing constants


  static const String appName = 'Orbirag';
  static const String appTagline = 'AI-Powered Research Assistant';
  static const String oriName = 'Ori';

  static const String routeSplash = '/';
  static const String routeOnboarding = '/onboarding';
  static const String routeOpening = '/opening';
  static const String routeLanding = '/landing';
  static const String routeLogin = '/login';
  static const String routeSignup = '/signup';
  static const String routeForgotPassword = '/forgot-password';

  static const String routeHome = '/home';
  static const String routeProfile = '/profile';
  static const String routeOriChat = '/ori-chat';
  static const String routeLiteratureRetrieval = '/literature-retrieval';
  static const String routePaperOrbit = '/paper-orbit';
  static const String routeChatWithPdf = '/chat-with-pdf';
  static const String routeVoiceInput = '/voice-input';

  static const String routeMyNotes = '/my-notes';
  static const String routeNewNote = '/new-note';
  static const String routeSavedPapers = '/saved-papers';
  static const String routeWordCounter = '/word-counter';
  static const String routePlagiarismCheck = '/plagiarism-check';
  static const String routeCitationGenerator = '/citation-generator';
  //admin routes
  static const String routeAdminLogin = '/admin-login';
  static const String routeAdminDashboard = '/admin-dashboard';

  static const List<Map<String, dynamic>> bottomNavItems = [
    {'icon': Icons.home_outlined, 'label': 'Home', 'route': routeHome},
    {'icon': Icons.chat_bubble_outline, 'label': 'Ori', 'route': routeOriChat},
    {'icon': Icons.search_outlined, 'label': 'Research', 'route': routeLiteratureRetrieval},
    {'icon': Icons.person_outline, 'label': 'Profile', 'route': routeProfile},
  ];

  static const List<Map<String, dynamic>> roles = [
    {'label': 'PhD', 'icon': Icons.school_outlined},
    {'label': 'Masters/MBA', 'icon': Icons.workspace_premium_outlined},
    {'label': 'Undergraduate', 'icon': Icons.menu_book_outlined},
    {'label': 'Lecturer or Academic Staff', 'icon': Icons.co_present_outlined},
    {'label': 'Industry Professional', 'icon': Icons.business_center_outlined},
  ];

  // ORI CHAT SUGGESTIONS
  static const List<String> suggestionChips = [
    'What is a research gap?',
    'How do I start a lit review?',
    'Help with methodology',
    'Citation styles',
    'Find research papers',
    'Write abstract',
  ];

  // PAPER STATUS FILTERS
  static const List<String> paperFilters = ['All', 'Analyzed', 'Reading', 'Unread'];
  static const List<String> paperStatuses = ['unread', 'reading', 'analyzed'];

  static const List<String> citationStyles = [
    'APA 7',
    'MLA 9',
    'Chicago',
    'IEEE',
    'Harvard',
  ];

  static const List<String> citationTabs = [
    'Upload Paper',
    'Paste URL',
    'Enter Manually',
  ];

  static const String samplePaperTitle =
      'Artificial Intelligence in Medical Diagnosis: A Review';
  static const String samplePaperFile = 'AI_Medical_Diagnosis.pdf';
  static const String sampleText =
      'The implications of this research are substancial for the field of '
      'cognitive behavioral therapy. Early interventions have shown a '
      'significant decrease in long-term symptom persistence.';

  static const String keyHasSeenOnboarding = 'has_seen_onboarding';
  static const String keyUserRole = 'user_role';
  static const String keyRememberMe = 'remember_me';
  static const String keySavedPapers = 'saved_papers';
  static const String keyNotes = 'notes';

static const String routeLibrary = '/library';
}

/// 8-Point Spacing Grid Tokens
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;    // 0.5x micro
  static const double sm = 8.0;    // 1x base unit
  static const double md = 12.0;   // 1.5x small gap
  static const double lg = 16.0;   // 2x standard padding
  static const double xl = 24.0;   // 3x section spacing
  static const double xxl = 32.0;  // 4x large gap
  static const double xxxl = 40.0; // 5x block spacing
  static const double huge = 48.0; // 6x screen spacer

  // Standard EdgeInsets shortcuts
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  static const EdgeInsets card = EdgeInsets.all(16);
  static const EdgeInsets cardCompact = EdgeInsets.all(12);
  static const EdgeInsets input = EdgeInsets.symmetric(horizontal: 16, vertical: 14);
}

/// Corner Radius Tokens
class AppRadius {
  AppRadius._();

  static const double xs = 6.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double pill = 999.0;

  static final BorderRadius borderXs = BorderRadius.circular(xs);
  static final BorderRadius borderSm = BorderRadius.circular(sm);
  static final BorderRadius borderMd = BorderRadius.circular(md);
  static final BorderRadius borderLg = BorderRadius.circular(lg);
  static final BorderRadius borderXl = BorderRadius.circular(xl);
  static final BorderRadius borderPill = BorderRadius.circular(pill);
}

/// Soft Ambient Elevation Shadows (Warm Ivory Tinted)
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(
      color: AppColors.softShadow,
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0C2B1530),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x142B1530),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];
}

class AppTextStyles {
  AppTextStyles._();

  // CORE TYPOGRAPHY HIERARCHY (Powered by Manrope)
  static TextStyle get h1 => GoogleFonts.manrope(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.6,
    height: 1.25,
  );

  static TextStyle get h2 => GoogleFonts.manrope(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static TextStyle get h3 => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.35,
  );

  static TextStyle get bodyLarge => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle get body => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static TextStyle get bodySmall => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle get caption => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.35,
  );

  static TextStyle get label => GoogleFonts.manrope(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.4,
  );

  // LEGACY ALIASES (Retained for 100% Backwards Compatibility)
  static TextStyle get heading => h1;
  static TextStyle get headingLarge => h1;
  static TextStyle get headingSmall => h3;

  static TextStyle get subheading => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle get subheadingLarge => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle get inputLabel => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get inputText => GoogleFonts.manrope(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle get hintText => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.hintText,
  );

  static TextStyle get button => GoogleFonts.manrope(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.3,
  );

  static TextStyle get buttonSmall => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle get link => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );

  static TextStyle get chatMessage => GoogleFonts.manrope(
    fontSize: 15,
    height: 1.45,
    color: AppColors.textPrimary,
  );

  static TextStyle get chatUserMessage => GoogleFonts.manrope(
    fontSize: 15,
    height: 1.45,
    color: Colors.white,
  );

  static TextStyle get chatTime => GoogleFonts.manrope(
    fontSize: 10,
    color: AppColors.textSecondary,
  );

  static TextStyle get statNumber => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get statLabel => GoogleFonts.manrope(
    fontSize: 11,
    color: AppColors.textSecondary,
  );

  static TextStyle get paperTitle => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get paperCategory => GoogleFonts.manrope(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static TextStyle get paperAuthors => GoogleFonts.manrope(
    fontSize: 13,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  static TextStyle get noteTitle => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get noteContent => GoogleFonts.manrope(
    fontSize: 13,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle get noteDate => GoogleFonts.manrope(
    fontSize: 11,
    color: AppColors.hintText,
  );

  static TextStyle get citationTitle => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get citationContent => GoogleFonts.manrope(
    fontSize: 14,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static TextStyle get wordCounterHeader => GoogleFonts.manrope(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get wordCounterSubheader => GoogleFonts.manrope(
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static TextStyle get wordCounterNumber => GoogleFonts.manrope(
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get voiceStatus => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get voiceTranscript => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static TextStyle get onboardingTitle => GoogleFonts.manrope(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get onboardingSubtitle => GoogleFonts.manrope(
    fontSize: 15,
    color: AppColors.textSecondary,
  );

  static TextStyle get onboardingRole => GoogleFonts.manrope(
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get onboardingRoleSelected => GoogleFonts.manrope(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
}
