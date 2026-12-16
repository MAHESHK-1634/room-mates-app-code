import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/expense_model.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/primary_button.dart';

class EditExpenseScreen extends StatefulWidget {
  final String expenseId;

  const EditExpenseScreen({
    super.key,
    required this.expenseId,
  });

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  late String _selectedCategory;
  late String _selectedPaidBy;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  bool _isSaving = false;
  final ExpenseRepository _repo = ExpenseRepository();
  ExpenseModel? _existingExpense;

  @override
  void initState() {
    super.initState();
    _existingExpense = _repo.getExpenseById(widget.expenseId);

    if (_existingExpense != null) {
      _nameController = TextEditingController(text: _existingExpense!.expenseName);
      _amountController = TextEditingController(
        text: _existingExpense!.amount % 1 == 0
            ? _existingExpense!.amount.toInt().toString()
            : _existingExpense!.amount.toString(),
      );
      _noteController = TextEditingController(text: _existingExpense!.note ?? '');
      _selectedCategory = _existingExpense!.category;
      _selectedPaidBy = _existingExpense!.paidBy;
      _selectedDate = _existingExpense!.date;
      _selectedTime = _parseTimeOfDay(_existingExpense!.time);
    } else {
      _nameController = TextEditingController();
      _amountController = TextEditingController();
      _noteController = TextEditingController();
      _selectedCategory = AppCategories.food;
      _selectedPaidBy = _repo.currentUser.name;
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    }
  }

  TimeOfDay _parseTimeOfDay(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      final hm = parts[0].split(':');
      var hour = int.parse(hm[0]);
      final minute = int.parse(hm[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour < 12) {
        hour += 12;
      } else if (parts.length > 1 &&
          parts[1].toUpperCase() == 'AM' &&
          hour == 12) {
        hour = 0;
      }
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    return AppDateFormatter.formatTime(dt);
  }

  void _handleUpdate() {
    if (!_repo.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only Admin can edit expenses'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isSaving = true);

      final parsedAmount = double.tryParse(_amountController.text.trim()) ?? 0.0;
      final payerObj = _repo.roommates.firstWhere(
        (r) => r.name.toLowerCase() == _selectedPaidBy.toLowerCase(),
        orElse: () => _repo.roommates.first,
      );

      final updated = _existingExpense!.copyWith(
        expenseName: _nameController.text.trim(),
        amount: parsedAmount,
        category: _selectedCategory,
        paidBy: _selectedPaidBy,
        paidByUserId: payerObj.id,
        date: _selectedDate,
        time: _formatTimeOfDay(_selectedTime),
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
        updatedAt: DateTime.now(),
        updatedBy: _repo.currentUser.id,
      );

      _repo.updateExpense(updated);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Expense "${updated.expenseName}" updated!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_existingExpense == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Expense')),
        body: const Center(child: Text('Expense not found')),
      );
    }

    // Role Guard
    if (!_repo.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Expense')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'Access Restricted: Only Admin has permission to edit expenses.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.error, fontSize: 16),
            ),
          ),
        ),
      );
    }

    final roommates = _repo.roommates;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Expense'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Expense Name
              const Text(
                'Expense Name *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'e.g. Milk, Electricity, Vegetables, Groceries',
                  prefixIcon: Icon(Icons.receipt_rounded, size: 20),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter expense name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Amount
              const Text(
                'Amount (₹) *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: '0',
                  prefixIcon: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Text(
                      '₹',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  prefixIconConstraints: BoxConstraints(minWidth: 36),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter amount';
                  }
                  final amount = double.tryParse(val.trim());
                  if (amount == null || amount <= 0) {
                    return 'Amount must be greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Category Selector
              const Text(
                'Category *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppCategories.all.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return CategoryChip(
                    category: cat,
                    isSelected: isSelected,
                    onSelected: (sel) {
                      if (sel) setState(() => _selectedCategory = cat);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Paid By Selector
              const Text(
                'Paid By *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: roommates.map((rm) {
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
                      if (selected) setState(() => _selectedPaidBy = rm.name);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Date & Time Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date *',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppDateFormatter.formatShort(_selectedDate),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Time *',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickTime,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatTimeOfDay(_selectedTime),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Note (Optional)
              const Text(
                'Note (Optional)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Add extra details or comments...',
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons: Update & Cancel
              PrimaryButton(
                label: 'Update Expense',
                isLoading: _isSaving,
                onPressed: _handleUpdate,
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
