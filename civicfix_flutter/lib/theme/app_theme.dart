// CivicFix — shared design system.
// One source of truth for colour, type and component style so the citizen
// form and the staff dashboard read as one product.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand
  static const brand = Color(0xFF0E7A5F); // civic green — "fix / resolve"
  static const brandDark = Color(0xFF0A5C47);
  static const ink = Color(0xFF0B2027); // deep header bar
  static const canvas = Color(0xFFF2F5F3); // app background (light)
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE3E9E5);
  static const canvasDark = Color(0xFF0E1512);
  static const surfaceDark = Color(0xFF17201C);

  // Status (semantic — NOT the brand accent)
  static const received = Color(0xFF5B7183); // slate
  static const routed = Color(0xFF2E7DF6); // blue
  static const inProgress = Color(0xFFE6A700); // amber
  static const escalated = Color(0xFFE23B3B); // red
  static const resolved = Color(0xFF17A866); // green
}

/// Status → colour.
Color statusColor(String s) {
  switch (s) {
    case 'received':
      return AppColors.received;
    case 'routed':
      return AppColors.routed;
    case 'in_progress':
      return AppColors.inProgress;
    case 'escalated':
      return AppColors.escalated;
    case 'resolved':
      return AppColors.resolved;
    default:
      return AppColors.received;
  }
}

/// Status → human label.
String statusLabel(String s) {
  switch (s) {
    case 'in_progress':
      return 'In progress';
    default:
      return s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
  }
}

/// Complaint type → icon.
IconData typeIcon(String t) {
  switch (t) {
    case 'pothole':
      return Icons.warning_amber_rounded;
    case 'garbage':
      return Icons.delete_outline_rounded;
    case 'streetlight':
      return Icons.lightbulb_outline_rounded;
    default:
      return Icons.report_gmailerrorred_outlined;
  }
}

/// Team → icon (for the routing badge).
IconData teamIcon(String team) {
  switch (team) {
    case 'Roads':
      return Icons.add_road_rounded;
    case 'Sanitation':
      return Icons.cleaning_services_rounded;
    case 'Electricity':
      return Icons.bolt_rounded;
    default:
      return Icons.groups_2_outlined;
  }
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.brand,
      surface: isDark ? AppColors.surfaceDark : AppColors.surface,
    );

    final baseText = GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );
    final display = GoogleFonts.plusJakartaSans;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? AppColors.canvasDark : AppColors.canvas,
      textTheme: baseText.copyWith(
        headlineSmall: display(
          textStyle: baseText.headlineSmall,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
        titleLarge: display(
          textStyle: baseText.titleLarge,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: display(
          textStyle: baseText.titleMedium,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      dividerColor: isDark ? Colors.white12 : AppColors.line,
    );
  }
}
