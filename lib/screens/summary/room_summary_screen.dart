import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/amount_card.dart';
import '../../widgets/summary_card.dart';
import 'balance_fund_screen.dart';

class RoomSummaryScreen extends StatefulWidget {
  final bool isStandalone;
  final int initialSegment;

  const RoomSummaryScreen({
    super.key,
    this.isStandalone = false,
    this.initialSegment = 0,
  });

  @override
  State<RoomSummaryScreen> createState() => _RoomSummaryScreenState();
}

class _RoomSummaryScreenState extends State<RoomSummaryScreen> {
  late int _selectedSegment;

  @override
  void initState() {
    super.initState();
    _selectedSegment = widget.initialSegment;
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExpenseRepository();

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final totalThisMonth = repo.totalThisMonth;
        final totalToday = repo.totalToday;
        final avgDaily = repo.averageDailyThisMonth;
        final totalCount = repo.thisMonthExpenses.length;
        final categoryBreakdown = repo.categoryBreakdownThisMonth;
        final roommates = repo.roommates;

        Widget expenseAnalyticsContent = SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Monthly overview banner
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Room Financial Summary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Overview for ${AppDateFormatter.formatMonthYear(DateTime.now())}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(AppRoutes.monthlySummary);
                    },
                    icon: const Icon(Icons.history_rounded, size: 15),
                    label: const Text('Past Months'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Hero Highlight Card
              AmountCard(
                title: 'Total This Month (${AppDateFormatter.formatMonthYear(DateTime.now()).split(' ').first})',
                amount: totalThisMonth,
                subtitle: 'Active shared room expenditure',
                icon: Icons.pie_chart_outline_rounded,
                isPrimary: true,
              ),
              const SizedBox(height: 14),

              // Quick metric cards row 1
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Total Today',
                      value: CurrencyFormatter.format(totalToday),
                      icon: Icons.today_rounded,
                      iconColor: AppColors.success,
                      backgroundColor: AppColors.successLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryCard(
                      title: 'Avg. Daily Spend',
                      value: CurrencyFormatter.format(avgDaily),
                      icon: Icons.trending_up_rounded,
                      iconColor: AppColors.info,
                      backgroundColor: AppColors.infoLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Quick metric cards row 2
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Monthly Expenses',
                      value: '$totalCount items',
                      icon: Icons.receipt_long_rounded,
                      iconColor: AppColors.primaryLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryCard(
                      title: 'Active Roommates',
                      value: '${roommates.length} people',
                      icon: Icons.group_rounded,
                      iconColor: AppColors.warning,
                      backgroundColor: AppColors.warningLight,
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.roommates);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Section 20: Category-wise Breakdown
              const Text(
                'Category-wise Breakdown',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              if (categoryBreakdown.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'No expense categories recorded yet this month.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: categoryBreakdown.entries.map((entry) {
                      final category = entry.key;
                      final amount = entry.value;
                      final percentage = totalThisMonth > 0
                          ? (amount / totalThisMonth * 100)
                          : 0.0;
                      final ratio = totalThisMonth > 0 ? (amount / totalThisMonth) : 0.0;
                      final iconData = AppCategories.getIcon(category);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withAlpha(20),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    iconData,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    category,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      CurrencyFormatter.format(amount),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${percentage.toStringAsFixed(1)}%',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 6,
                                backgroundColor: AppColors.surfaceVariant,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 80),
            ],
          ),
        );

        Widget bodyContent = Column(
          children: [
            // Top Segment Switcher: Fund & Balances vs Expense Analytics
            Container(
              margin: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedSegment = 0),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _selectedSegment == 0 ? AppColors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedSegment == 0
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(12),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_wallet_rounded,
                              size: 16,
                              color: _selectedSegment == 0
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Fund & Balances',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: _selectedSegment == 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _selectedSegment == 0
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedSegment = 1),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _selectedSegment == 1 ? AppColors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedSegment == 1
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(12),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pie_chart_rounded,
                              size: 16,
                              color: _selectedSegment == 1
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Expense Analytics',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: _selectedSegment == 1
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _selectedSegment == 1
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Active Tab Content
            Expanded(
              child: _selectedSegment == 0
                  ? const BalanceFundScreen(isStandalone: false)
                  : expenseAnalyticsContent,
            ),
          ],
        );

        if (widget.isStandalone) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('Room Summary & Balances'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: bodyContent,
          );
        }

        return bodyContent;
      },
    );
  }
}
