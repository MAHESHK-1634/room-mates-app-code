import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../widgets/role_badge.dart';
import '../collections/collection_form_sheet.dart';
import '../expenses/expense_list_screen.dart';
import '../roommates/roommate_form_sheet.dart';
import '../roommates/roommates_screen.dart';
import '../summary/room_summary_screen.dart';
import 'home_tab.dart';

class DashboardScreen extends StatefulWidget {
  final int initialTab;

  const DashboardScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _currentIndex;
  final ExpenseRepository _repo = ExpenseRepository();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final isAdmin = _repo.isAdmin;
        final room = _repo.room;

        final List<Widget> tabs = [
          HomeTab(
            onViewAllExpenses: () => _switchTab(1),
          ),
          const ExpenseListScreen(isStandalone: false),
          const RoomSummaryScreen(isStandalone: false),
          const RoommatesScreen(isStandalone: false),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 18,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name.split(' - ').first,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      room.code,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: RoleBadge(
                  role: _repo.currentRole,
                ),
              ),
              const SizedBox(width: 8),

              // Settings Action
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined, size: 22),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.settings);
                },
              ),
              const SizedBox(width: 8),
            ],
          ),

          body: IndexedStack(
            index: _currentIndex,
            children: tabs,
          ),

          // Floating Action Button: Admin ONLY
          floatingActionButton: isAdmin
              ? (_currentIndex == 3
                  ? FloatingActionButton.extended(
                      onPressed: () {
                        RoommateFormSheet.show(context);
                      },
                      icon: const Icon(Icons.person_add_rounded, size: 22),
                      label: const Text(
                        'Add Roommate',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    )
                  : (_currentIndex == 2
                      ? FloatingActionButton.extended(
                          onPressed: () {
                            CollectionFormSheet.show(context);
                          },
                          icon: const Icon(Icons.savings_rounded, size: 22),
                          backgroundColor: AppColors.success,
                          label: const Text(
                            'Collect Money',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        )
                      : FloatingActionButton.extended(
                          onPressed: () {
                            Navigator.of(context).pushNamed(AppRoutes.addExpense);
                          },
                          icon: const Icon(Icons.add_rounded, size: 22),
                          label: const Text(
                            'Add Expense',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        )))
              : null,

          // Bottom Navigation Bar
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _switchTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Expenses',
              ),
              NavigationDestination(
                icon: Icon(Icons.pie_chart_outline_rounded),
                selectedIcon: Icon(Icons.pie_chart_rounded),
                label: 'Summary',
              ),
              NavigationDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(Icons.group_rounded),
                label: 'Roommates',
              ),
            ],
          ),
        );
      },
    );
  }
}
