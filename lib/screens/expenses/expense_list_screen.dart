import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../models/expense_model.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expense_card.dart';
import 'expense_filter_sheet.dart';

class ExpenseListScreen extends StatefulWidget {
  final bool isStandalone;

  const ExpenseListScreen({
    super.key,
    this.isStandalone = false,
  });

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ExpenseRepository _repo = ExpenseRepository();
  ExpenseFilterCriteria _criteria = const ExpenseFilterCriteria();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ExpenseFilterSheet(
        initialCriteria: _criteria,
        onApply: (newCriteria) {
          setState(() => _criteria = newCriteria);
        },
      ),
    );
  }

  // Groups expenses by date string (e.g. "05 OCT 2026")
  Map<String, List<ExpenseModel>> _groupExpensesByDate(
    List<ExpenseModel> items,
  ) {
    final Map<String, List<ExpenseModel>> groups = {};
    for (final item in items) {
      final key = AppDateFormatter.formatDateGroup(item.date);
      if (!groups.containsKey(key)) {
        groups[key] = [];
      }
      groups[key]!.add(item);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final filteredList = _repo.filterExpenses(
          query: _searchController.text,
          category: _criteria.category,
          paidBy: _criteria.paidBy,
          dateFilter: _criteria.dateFilter,
          customDate: _criteria.customDate,
        );

        final totalFiltered = filteredList.fold(
          0.0,
          (sum, item) => sum + item.amount,
        );

        final grouped = _groupExpensesByDate(filteredList);

        Widget content = Column(
          children: [
            // Top Search Bar & Filter Button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              color: AppColors.surface,
              child: Column(
                children: [
                  Row(
                    children: [
                      // Search TextField
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search by name, category, or payer...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Filter Button
                      Badge(
                        isLabelVisible: !_criteria.isDefault,
                        child: InkWell(
                          onTap: _openFilterSheet,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: !_criteria.isDefault
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: !_criteria.isDefault
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: !_criteria.isDefault
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Active Filters Bar
                  if (!_criteria.isDefault) ...[
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (_criteria.dateFilter != 'All')
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(
                                label: Text(
                                  _criteria.dateFilter == 'Custom Date' &&
                                          _criteria.customDate != null
                                      ? AppDateFormatter.formatShort(
                                          _criteria.customDate!,
                                        )
                                      : _criteria.dateFilter,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () {
                                  setState(() {
                                    _criteria = _criteria.copyWith(
                                      dateFilter: 'All',
                                      customDate: null,
                                    );
                                  });
                                },
                              ),
                            ),
                          if (_criteria.category != 'All')
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(
                                label: Text(
                                  _criteria.category,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () {
                                  setState(() {
                                    _criteria = _criteria.copyWith(
                                      category: 'All',
                                    );
                                  });
                                },
                              ),
                            ),
                          if (_criteria.paidBy != 'All')
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(
                                label: Text(
                                  'Paid by: ${_criteria.paidBy}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () {
                                  setState(() {
                                    _criteria = _criteria.copyWith(
                                      paidBy: 'All',
                                    );
                                  });
                                },
                              ),
                            ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _criteria = const ExpenseFilterCriteria();
                              });
                            },
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: const Text(
                              'Clear All',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const Divider(height: 1),

            // Expense List Body grouped by date
            Expanded(
              child: filteredList.isEmpty
                  ? (_searchController.text.isNotEmpty || !_criteria.isDefault
                      ? EmptyState.noSearchResults(
                          onClear: () {
                            setState(() {
                              _searchController.clear();
                              _criteria = const ExpenseFilterCriteria();
                            });
                          },
                        )
                      : EmptyState.noExpenses(
                          onAdd: _repo.isAdmin
                              ? () => Navigator.of(context).pushNamed(
                                    AppRoutes.addExpense,
                                  )
                              : null,
                        ))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                      itemCount: grouped.keys.length,
                      itemBuilder: (context, groupIndex) {
                        final dateHeader = grouped.keys.elementAt(groupIndex);
                        final itemsInGroup = grouped[dateHeader]!;
                        final groupTotal = itemsInGroup.fold(
                          0.0,
                          (sum, it) => sum + it.amount,
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date Group Header
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 8,
                                left: 4,
                                right: 4,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        dateHeader,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    CurrencyFormatter.format(groupTotal),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Items in this date group
                            ...itemsInGroup.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: ExpenseCard(
                                  expense: item,
                                  showDate: false,
                                  onTap: () {
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.expenseDetails,
                                      arguments: item.id,
                                    );
                                  },
                                ),
                              );
                            }),
                          ],
                        );
                      },
                    ),
            ),

            // Section 13: Bottom Total Bar showing live filtered sum
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    offset: const Offset(0, -2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Showing ${filteredList.length} expenses',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Total Filtered Amount',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      CurrencyFormatter.format(totalFiltered),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

        if (widget.isStandalone) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('All Expenses'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: content,
          );
        }

        return content;
      },
    );
  }
}
