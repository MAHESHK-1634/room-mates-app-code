import 'package:flutter/material.dart';

class AppColors {
  // Primary brand palette - Deep Indigo / Blue
  static const Color primary = Color(0xFF1E3A8A); // Deep Indigo
  static const Color primaryLight = Color(0xFF3B82F6); // Vibrant Blue
  static const Color primaryDark = Color(0xFF172554); // Deep Midnight Blue

  // Supporting status colors
  static const Color success = Color(0xFF16A34A); // Green: paid / completed
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color error = Color(0xFFDC2626); // Red: delete / negative
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706); // Orange/Amber: pending / alert
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF0284C7); // Cyan/Sky blue
  static const Color infoLight = Color(0xFFE0F2FE);

  // Background and Neutral surfaces
  static const Color background = Color(0xFFF8FAFC); // Clean off-white
  static const Color surface = Color(0xFFFFFFFF); // Card white
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Light slate
  static const Color border = Color(0xFFE2E8F0); // Subtle border

  // Text colors
  static const Color textPrimary = Color(0xFF0F172A); // Dark slate
  static const Color textSecondary = Color(0xFF475569); // Muted slate
  static const Color textMuted = Color(0xFF94A3B8); // Subtle hint
}

class AppCategories {
  static const String food = 'Food';
  static const String groceries = 'Groceries';
  static const String electricity = 'Electricity';
  static const String water = 'Water';
  static const String internet = 'Internet';
  static const String gas = 'Gas';
  static const String rent = 'Rent';
  static const String maintenance = 'Maintenance';
  static const String travel = 'Travel';
  static const String other = 'Other';

  static const List<String> all = [
    food,
    groceries,
    electricity,
    water,
    internet,
    gas,
    rent,
    maintenance,
    travel,
    other,
  ];

  static IconData getIcon(String category) {
    switch (category) {
      case food:
        return Icons.restaurant_rounded;
      case groceries:
        return Icons.shopping_basket_rounded;
      case electricity:
        return Icons.bolt_rounded;
      case water:
        return Icons.water_drop_rounded;
      case internet:
        return Icons.wifi_rounded;
      case gas:
        return Icons.local_fire_department_rounded;
      case rent:
        return Icons.home_rounded;
      case maintenance:
        return Icons.build_rounded;
      case travel:
        return Icons.directions_bus_rounded;
      case other:
      default:
        return Icons.receipt_long_rounded;
    }
  }

  static Color getColor(String category) {
    switch (category) {
      case food:
        return const Color(0xFFEA580C); // Warm Orange
      case groceries:
        return const Color(0xFF16A34A); // Forest Green
      case electricity:
        return const Color(0xFFEAB308); // Electric Yellow/Gold
      case water:
        return const Color(0xFF0284C7); // Water Blue
      case internet:
        return const Color(0xFF6366F1); // Indigo
      case gas:
        return const Color(0xFFDC2626); // Gas Red
      case rent:
        return const Color(0xFF7C3AED); // Deep Purple
      case maintenance:
        return const Color(0xFF0D9488); // Teal
      case travel:
        return const Color(0xFF2563EB); // Royal Blue
      case other:
      default:
        return const Color(0xFF64748B); // Slate Gray
    }
  }
}
