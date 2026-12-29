import 'package:material_ui/material_ui.dart';

abstract class AppColors {
  // Brand Palette - Light Mode
  static const Color primaryLight = Color(0xFF1E3A8A); // Deep Navy
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color primaryContainerLight = Color(0xFFDBEFEF);
  static const Color onPrimaryContainerLight = Color(0xFF0F172A);

  static const Color secondaryLight = Color(0xFF0D9488); // Teal Accent
  static const Color onSecondaryLight = Color(0xFFFFFFFF);

  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color onSurfaceLight = Color(0xFF0F172A);
  static const Color surfaceVariantLight = Color(0xFFE2E8F0);
  static const Color outlineLight = Color(0xFF94A3B8);

  // Brand Palette - Dark Mode
  static const Color primaryDark = Color(0xFF60A5FA); // Soft Blue
  static const Color onPrimaryDark = Color(0xFF0F172A);
  static const Color primaryContainerDark = Color(0xFF1E293B);
  static const Color onPrimaryContainerDark = Color(0xFFF1F5F9);

  static const Color secondaryDark = Color(0xFF2DD4BF);
  static const Color onSecondaryDark = Color(0xFF0F172A);

  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color onSurfaceDark = Color(0xFFF8FAFC);
  static const Color surfaceVariantDark = Color(0xFF1E293B);
  static const Color outlineDark = Color(0xFF64748B);

  // Domain Semantic Status Colors (Used in stock alerts, receiving, picking)
  static const Color success = Color(0xFF10B981); // Stock Confirmed / Positive
  static const Color warning = Color(0xFFF59E0B); // Low Stock Alert
  static const Color error = Color(0xFFEF4444); // Out of Stock / Damaged
  static const Color info = Color(0xFF3B82F6); // In Transit
}
