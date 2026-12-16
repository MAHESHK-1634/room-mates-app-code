import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../models/expense_model.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/amount_card.dart';
import '../../widgets/expense_card.dart';
import '../../widgets/summary_card.dart';

class MonthOption {
  final String label;
  final int year;
  final int month;

  const MonthOption({
    required this.label,
    required this.year,
    required this.month,
  });
}

class MonthlySummaryScreen extends StatefulWidget {
  const MonthlySummaryScreen({super.key});

  @override
  State<MonthlySummaryScreen> createState() => _MonthlySummaryScreenState();
}

class _MonthlySummaryScreenState extends State<MonthlySummaryScreen> {
  late List<MonthOption> _months;
  late MonthOption _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _months = List.generate(6, (index) {
      final date = DateTime(now.year, now.month - index, 1);
      return MonthOption(
        label: AppDateFormatter.formatMonthYear(date),
        year: date.year,
        month: date.month,
      );
    });
    _selectedMonth = _months.first;
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExpenseRepository();

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final stats = repo.getMonthStats(
          _selectedMonth.year,
          _selectedMonth.month,
        );

        final monthExpenses = stats['expenses'] as List<ExpenseModel>;
        final totalAmount = (stats['total'] as double?) ?? 0.0;
        final count = (stats['count'] as int?) ?? 0;
        final avgDaily = (stats['avgDaily'] as double?) ?? 0.0;
        final highest = (stats['highest'] as double?) ?? 0.0;
        final lowest = (stats['lowest'] as double?) ?? 0.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Monthly Summary'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Month Selector Horizontal Scroll
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _months.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final item = _months[idx];
                      final isSelected = item.label == _selectedMonth.label;
                      return ChoiceChip(
                        label: Text(item.label),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedMonth = item);
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),

                // Hero Month Total Card
                AmountCard(
                  title: 'Total for ${_selectedMonth.label}',
                  amount: totalAmount,
                  subtitle: '$count expenses recorded this month',
                  icon: Icons.calendar_view_month_rounded,
                  isPrimary: true,
                ),
                const SizedBox(height: 16),

                // Key Monthly Metrics
                const Text(
                  'Month Statistics',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Total Expenses',
                        value: '$count items',
                        icon: Icons.receipt_long_rounded,
                        iconColor: AppColors.primaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'Average Daily',
                        value: CurrencyFormatter.format(avgDaily),
                        icon: Icons.trending_up_rounded,
                        iconColor: AppColors.info,
                        backgroundColor: AppColors.infoLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Highest Expense',
                        value: CurrencyFormatter.format(highest),
                        icon: Icons.arrow_upward_rounded,
                        iconColor: AppColors.error,
                        backgroundColor: AppColors.errorLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'Lowest Expense',
                        value: CurrencyFormatter.format(lowest),
                        icon: Icons.arrow_downward_rounded,
                        iconColor: AppColors.success,
                        backgroundColor: AppColors.successLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Monthly History & Comparisons
                const Text(
                  'Monthly History & Comparisons',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: _months.map((m) {
                      final isCurrentSelected = m.label == _selectedMonth.label;
                      final mStats = repo.getMonthStats(m.year, m.month);
                      final amount = (mStats['total'] as double?) ?? 0.0;

                      return InkWell(
                        onTap: () {
                          setState(() => _selectedMonth = m);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: m != _months.last
                                ? const Border(
                                    bottom: BorderSide(
                                      color: AppColors.border,
                                      width: 0.8,
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isCurrentSelected
                                        ? Icons.radio_button_checked_rounded
                                        : Icons.radio_button_off_rounded,
                                    size: 18,
                                    color: isCurrentSelected
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    m.label,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isCurrentSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isCurrentSelected
                                          ? AppColors.primary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                CurrencyFormatter.format(amount),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isCurrentSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),

                // Expenses in this month
                if (monthExpenses.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Expenses in ${_selectedMonth.label}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${monthExpenses.length} items',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: monthExpenses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final item = monthExpenses[idx];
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
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
