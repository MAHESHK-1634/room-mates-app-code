import 'package:flutter/material.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/primary_button.dart';

class ExpenseFilterCriteria {
  final String dateFilter; // 'All', 'Today', 'Yesterday', 'This Week', 'This Month', 'Custom Date'
  final DateTime? customDate;
  final String category; // 'All' or category name
  final String paidBy; // 'All' or member name

  const ExpenseFilterCriteria({
    this.dateFilter = 'All',
    this.customDate,
    this.category = 'All',
    this.paidBy = 'All',
  });

  bool get isDefault =>
      dateFilter == 'All' &&
      customDate == null &&
      category == 'All' &&
      paidBy == 'All';

  ExpenseFilterCriteria copyWith({
    String? dateFilter,
    DateTime? customDate,
    String? category,
    String? paidBy,
  }) {
    return ExpenseFilterCriteria(
      dateFilter: dateFilter ?? this.dateFilter,
      customDate: customDate ?? this.customDate,
      category: category ?? this.category,
      paidBy: paidBy ?? this.paidBy,
    );
  }
}

class ExpenseFilterSheet extends StatefulWidget {
  final ExpenseFilterCriteria initialCriteria;
  final ValueChanged<ExpenseFilterCriteria> onApply;

  const ExpenseFilterSheet({
    super.key,
    required this.initialCriteria,
    required this.onApply,
  });

  @override
  State<ExpenseFilterSheet> createState() => _ExpenseFilterSheetState();
}

class _ExpenseFilterSheetState extends State<ExpenseFilterSheet> {
  late String _selectedDateFilter;
  DateTime? _customDate;
  late String _selectedCategory;
  late String _selectedPaidBy;

  final List<String> _dateOptions = [
    'All',
    'Today',
    'Yesterday',
    'This Week',
    'This Month',
    'Custom Date',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDateFilter = widget.initialCriteria.dateFilter;
    _customDate = widget.initialCriteria.customDate;
    _selectedCategory = widget.initialCriteria.category;
    _selectedPaidBy = widget.initialCriteria.paidBy;
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _customDate = picked;
        _selectedDateFilter = 'Custom Date';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExpenseRepository();
    final roommates = repo.roommates;

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sheet Title & Reset
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter Expenses',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedDateFilter = 'All';
                      _customDate = null;
                      _selectedCategory = 'All';
                      _selectedPaidBy = 'All';
                    });
                  },
                  child: const Text('Reset All'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Date Filters
            const Text(
              'Date',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _dateOptions.map((option) {
                final isSelected = _selectedDateFilter == option;
                return ChoiceChip(
                  label: Text(
                    option == 'Custom Date' && _customDate != null
                        ? 'Date: ${AppDateFormatter.formatShort(_customDate!)}'
                        : option,
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (option == 'Custom Date') {
                      _pickCustomDate();
                    } else {
                      setState(() {
                        _selectedDateFilter = option;
                        _customDate = null;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Category Filters
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All Categories'),
                  selected: _selectedCategory == 'All',
                  onSelected: (selected) {
                    setState(() => _selectedCategory = 'All');
                  },
                ),
                ...AppCategories.all.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return CategoryChip(
                    category: cat,
                    isSelected: isSelected,
                    onSelected: (sel) {
                      setState(() => _selectedCategory = sel ? cat : 'All');
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 20),

            // Paid By Filters
            const Text(
              'Paid By',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All Roommates'),
                  selected: _selectedPaidBy == 'All',
                  onSelected: (selected) {
                    setState(() => _selectedPaidBy = 'All');
                  },
                ),
                ...roommates.map((rm) {
                  final isSelected = _selectedPaidBy == rm.name;
                  return ChoiceChip(
                    label: Text(rm.name),
                    selected: isSelected,
                    avatar: CircleAvatar(
                      backgroundColor: isSelected
                          ? Colors.white
                          : AppColors.primaryLight.withAlpha(50),
                      child: Text(
                        rm.name[0],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.primaryDark,
                        ),
                      ),
                    ),
                    onSelected: (selected) {
                      setState(() => _selectedPaidBy = selected ? rm.name : 'All');
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 28),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Apply Filters',
                    onPressed: () {
                      widget.onApply(
                        ExpenseFilterCriteria(
                          dateFilter: _selectedDateFilter,
                          customDate: _customDate,
                          category: _selectedCategory,
                          paidBy: _selectedPaidBy,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
