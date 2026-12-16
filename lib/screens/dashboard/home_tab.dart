import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app/routes.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/amount_card.dart';
import '../../widgets/expense_card.dart';
import '../../widgets/summary_card.dart';

class HomeTab extends StatelessWidget {
  final VoidCallback onViewAllExpenses;

  const HomeTab({
    super.key,
    required this.onViewAllExpenses,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExpenseRepository();

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final currentUser = repo.currentUser;
        final totalMonth = repo.totalThisMonth;
        final totalToday = repo.totalToday;
        final totalExpenses = repo.totalExpensesCount;
        final roommatesCount = repo.activeRoommatesCount;
        final todayExpenses = repo.todayExpenses;
        final recentExpenses = repo.expenses.take(5).toList();

        return RefreshIndicator(
          onRefresh: () async {
            // Simulated local refresh
            await Future.delayed(const Duration(milliseconds: 300));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Section: Greeting & Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${_getGreeting()}, ${currentUser.name}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (repo.isAdmin)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withAlpha(25),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Admin',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'View Only',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Room Expense Overview',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppDateFormatter.formatWithDay(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),

                // Room Pool Fund Balance Card
                InkWell(
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.balance);
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: repo.balanceAmount >= 0
                            ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                            : [const Color(0xFF7F1D1D), const Color(0xFF991B1B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(20),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Current Pool Balance',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: repo.balanceAmount >= 0
                                    ? AppColors.success.withAlpha(50)
                                    : Colors.black.withAlpha(50),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: repo.balanceAmount >= 0
                                      ? AppColors.success
                                      : Colors.white54,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                repo.balanceAmount >= 0 ? 'Surplus' : 'Deficit',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          CurrencyFormatter.format(repo.balanceAmount),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Collected: ${CurrencyFormatter.format(repo.totalCollected)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Expenses: ${CurrencyFormatter.format(repo.totalAllExpenses)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Primary Highlight Card: Total This Month
                AmountCard(
                  title: 'Total This Month (${DateFormat('MMMM').format(DateTime.now())})',
                  amount: totalMonth,
                  subtitle: '${repo.thisMonthExpenses.length} room expenses recorded',
                  icon: Icons.calendar_month_rounded,
                  isPrimary: true,
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.summary);
                  },
                ),
                const SizedBox(height: 14),

                // Secondary Metric Cards (Today, Total Expenses, Roommates)
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Today',
                        value: CurrencyFormatter.format(totalToday),
                        icon: Icons.today_rounded,
                        iconColor: AppColors.success,
                        backgroundColor: AppColors.successLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'Total Expenses',
                        value: '$totalExpenses',
                        icon: Icons.receipt_long_rounded,
                        iconColor: AppColors.primaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Roommates',
                        value: '$roommatesCount Members',
                        icon: Icons.group_rounded,
                        iconColor: AppColors.warning,
                        backgroundColor: AppColors.warningLight,
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.roommates);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'Avg. Daily Spend',
                        value: CurrencyFormatter.format(
                          repo.averageDailyThisMonth,
                        ),
                        icon: Icons.trending_up_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        backgroundColor: const Color(0xFFF5F3FF),
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.summary);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Section 9: Today's Expenses
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Today's Expenses",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${todayExpenses.length} items',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (todayExpenses.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'No expenses recorded today yet.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: todayExpenses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = todayExpenses[index];
                      return ExpenseCard(
                        expense: item,
                        showDate: false,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.expenseDetails,
                            arguments: item.id,
                          );
                        },
                      );
                    },
                  ),
                const SizedBox(height: 28),

                // Section 10: Recent Expenses
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Expenses',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: onViewAllExpenses,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Row(
                        children: [
                          Text(
                            'View All',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recentExpenses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = recentExpenses[index];
                    return ExpenseCard(
                      expense: item,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.expenseDetails,
                          arguments: item.id,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }
}
