// CivicFix — shared design system (sidebar "operations center" look).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand
  static const brand = Color(0xFFF59E0B); // primary amber
  static const brandDark = Color(
    0xFFB45309,
  ); // deep amber (buttons/links on white)
  static const navy = Color(0xFF0B1F3A); // sidebar
  static const navyHover = Color(0xFF13294C);
  static const canvas = Color(0xFFFBF8F2); // warm content background
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFECE7DD);
  static const canvasDark = Color(0xFF17130C);
  static const surfaceDark = Color(0xFF221C12);

  // Status
  static const open = Color(0xFF475569); // slate
  static const inProgress = Color(0xFFF59E0B); // amber
  static const resolved = Color(0xFF16A34A); // green
  static const overdue = Color(0xFFDC2626); // red
  static const unassigned = Color(0xFF7C3AED); // purple

  // Priority
  static const high = Color(0xFFDC2626);
  static const medium = Color(0xFFF59E0B);
  static const low = Color(0xFF64748B);

  // Attention banner
  static const attnBg = Color(0xFFFFF6E9);
  static const attnLine = Color(0xFFFCE3BD);
  static const attn = Color(0xFFEA8C00);

  // Recurring / chronic issue (came back after being fixed)
  static const recurring = Color(0xFFB91C1C); // deep red
}

Color statusColor(String s) {
  switch (s) {
    case 'open':
      return AppColors.open;
    case 'pending':
      return AppColors.unassigned;
    case 'in_progress':
      return AppColors.inProgress;
    case 'resolved':
      return AppColors.resolved;
    default:
      return AppColors.low;
  }
}

String statusLabel(String s) {
  switch (s) {
    case 'in_progress':
      return 'In progress';
    case 'open':
      return 'Open';
    case 'pending':
      return 'Pending';
    case 'resolved':
      return 'Resolved';
    default:
      return s;
  }
}

Color priorityColor(String p) {
  switch (p) {
    case 'high':
      return AppColors.high;
    case 'medium':
      return AppColors.medium;
    default:
      return AppColors.low;
  }
}

IconData typeIcon(String t) {
  switch (t) {
    case 'pothole':
      return Icons.warning_amber_rounded;
    case 'garbage':
      return Icons.delete_outline_rounded;
    case 'streetlight':
      return Icons.lightbulb_outline_rounded;
    case 'drainage':
      return Icons.water_drop_outlined;
    case 'water_leak':
      return Icons.water_damage_rounded;
    case 'manhole':
      return Icons.dangerous_rounded;
    case 'fallen_tree':
      return Icons.park_rounded;
    case 'dead_animal':
      return Icons.pets_rounded;
    case 'debris':
      return Icons.construction_rounded;
    case 'mosquito':
      return Icons.bug_report_rounded;
    case 'signal':
      return Icons.traffic_rounded;
    case 'sign':
      return Icons.signpost_rounded;
    default:
      return Icons.report_gmailerrorred_outlined;
  }
}

/// Short human label for an issue type (used on map pins and chips).
String typeLabel(String t) {
  switch (t) {
    case 'pothole':
      return 'Pothole';
    case 'drainage':
      return 'Drainage';
    case 'garbage':
      return 'Garbage';
    case 'streetlight':
      return 'Streetlight';
    case 'water_leak':
      return 'Water leak';
    case 'manhole':
      return 'Open manhole';
    case 'fallen_tree':
      return 'Fallen tree';
    case 'dead_animal':
      return 'Dead animal';
    case 'debris':
      return 'Debris';
    case 'mosquito':
      return 'Stagnant water';
    case 'signal':
      return 'Traffic signal';
    case 'sign':
      return 'Damaged sign';
    default:
      return 'Other';
  }
}

/// Icon + colour per city department (for Analytics / Departments views).
IconData departmentIcon(String d) {
  switch (d) {
    case 'Roads':
      return Icons.add_road_rounded;
    case 'Drainage & Sewage':
      return Icons.water_drop_rounded;
    case 'Garbage & Sanitation':
      return Icons.delete_sweep_rounded;
    case 'Streetlights':
      return Icons.lightbulb_rounded;
    default:
      return Icons.apartment_rounded;
  }
}

Color departmentColor(String d) {
  switch (d) {
    case 'Roads':
      return const Color(0xFFB45309); // deep amber
    case 'Drainage & Sewage':
      return const Color(0xFF2563EB); // blue
    case 'Garbage & Sanitation':
      return const Color(0xFF16A34A); // green
    case 'Streetlights':
      return const Color(0xFF7C3AED); // purple
    default:
      return AppColors.low;
  }
}

IconData categoryIcon(String c) {
  switch (c) {
    case 'Roads':
      return Icons.add_road_rounded;
    case 'Sanitation':
      return Icons.cleaning_services_rounded;
    case 'Infrastructure':
      return Icons.bolt_rounded;
    default:
      return Icons.apartment_rounded;
  }
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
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
      scaffoldBackgroundColor: isDark ? AppColors.canvasDark : AppColors.canvas,
      textTheme: baseText.copyWith(
        headlineMedium: display(
          textStyle: baseText.headlineMedium,
          fontWeight: FontWeight.w800,
        ),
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
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brandDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      dividerColor: isDark ? Colors.white12 : AppColors.line,
    );
  }
}
