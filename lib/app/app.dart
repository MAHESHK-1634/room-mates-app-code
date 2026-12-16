import 'package:flutter/material.dart';
import 'routes.dart';
import 'theme.dart';

class RoomExpenseApp extends StatelessWidget {
  const RoomExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Room Expense',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
