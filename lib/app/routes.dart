import 'package:flutter/material.dart';
import '../repositories/expense_repository.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/expenses/add_expense_screen.dart';
import '../screens/expenses/edit_expense_screen.dart';
import '../screens/expenses/expense_details_screen.dart';
import '../screens/expenses/expense_list_screen.dart';
import '../screens/roommates/roommates_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/summary/balance_fund_screen.dart';
import '../screens/summary/monthly_summary_screen.dart';
import '../screens/summary/room_summary_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String expenses = '/expenses';
  static const String expenseDetails = '/expense-details';
  static const String addExpense = '/add-expense';
  static const String editExpense = '/edit-expense';
  static const String summary = '/summary';
  static const String monthlySummary = '/monthly-summary';
  static const String roommates = '/roommates';
  static const String balance = '/balance';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());

      case expenses:
        return MaterialPageRoute(
          builder: (_) => const ExpenseListScreen(isStandalone: true),
        );

      case expenseDetails:
        final expenseId = routeSettings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ExpenseDetailsScreen(expenseId: expenseId),
        );

      case addExpense:
        // Role check
        if (!ExpenseRepository().isAdmin) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Access Denied')),
              body: const Center(
                child: Text('Only Admin can add expenses.'),
              ),
            ),
          );
        }
        return MaterialPageRoute(builder: (_) => const AddExpenseScreen());

      case editExpense:
        final expenseId = routeSettings.arguments as String? ?? '';
        if (!ExpenseRepository().isAdmin) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Access Denied')),
              body: const Center(
                child: Text('Only Admin can edit expenses.'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => EditExpenseScreen(expenseId: expenseId),
        );

      case summary:
        return MaterialPageRoute(
          builder: (_) => const RoomSummaryScreen(isStandalone: true),
        );

      case monthlySummary:
        return MaterialPageRoute(
          builder: (_) => const MonthlySummaryScreen(),
        );

      case roommates:
        return MaterialPageRoute(
          builder: (_) => const RoommatesScreen(isStandalone: true),
        );

      case balance:
        return MaterialPageRoute(
          builder: (_) => const BalanceFundScreen(isStandalone: true),
        );

      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Page Not Found')),
            body: Center(
              child: Text('No route defined for ${routeSettings.name}'),
            ),
          ),
        );
    }
  }
}
