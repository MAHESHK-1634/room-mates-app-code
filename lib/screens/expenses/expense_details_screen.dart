import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../models/expense_model.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/confirmation_dialog.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  final String expenseId;

  const ExpenseDetailsScreen({
    super.key,
    required this.expenseId,
  });

  Future<void> _handleDelete(BuildContext context, ExpenseModel expense) async {
    final confirmed = await ConfirmationDialog.showDeleteExpense(
      context,
      expenseName: expense.expenseName,
    );

    if (confirmed == true && context.mounted) {
      final success = ExpenseRepository().deleteExpense(expense.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Expense "${expense.expenseName}" deleted'),
            backgroundColor: AppColors.textPrimary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExpenseRepository();

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final expense = repo.getExpenseById(expenseId);
        final isAdmin = repo.isAdmin;

        if (expense == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Expense Details')),
            body: const Center(child: Text('Expense not found')),
          );
        }

        final catColor = AppCategories.getColor(expense.category);
        final catIcon = AppCategories.getIcon(expense.category);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Expense Details'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              if (isAdmin) ...[
                IconButton(
                  tooltip: 'Edit Expense',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.editExpense,
                      arguments: expense.id,
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Delete Expense',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  onPressed: () => _handleDelete(context, expense),
                ),
              ],
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prominent Hero Amount Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Category badge icon
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: catColor.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(catIcon, color: catColor, size: 32),
                      ),
                      const SizedBox(height: 14),

                      // Expense Name
                      Text(
                        expense.expenseName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Amount
                      Text(
                        CurrencyFormatter.format(expense.amount),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),

                      Text(
                        'Paid on ${AppDateFormatter.formatFull(expense.date)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Detailed Info Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EXPENSE INFORMATION',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category Row
                      _buildDetailRow(
                        icon: catIcon,
                        iconColor: catColor,
                        label: 'Category',
                        value: expense.category,
                      ),
                      const Divider(height: 24),

                      // Paid By Row
                      _buildDetailRow(
                        icon: Icons.person_rounded,
                        iconColor: AppColors.primaryLight,
                        label: 'Paid By',
                        value: expense.paidBy,
                        customValueWidget: Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor:
                                  AppColors.primary.withAlpha(25),
                              child: Text(
                                expense.paidBy.isNotEmpty
                                    ? expense.paidBy[0]
                                    : '?',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              expense.paidBy,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 24),

                      // Date Row
                      _buildDetailRow(
                        icon: Icons.calendar_today_rounded,
                        iconColor: AppColors.textSecondary,
                        label: 'Date',
                        value: AppDateFormatter.formatFull(expense.date),
                      ),
                      const Divider(height: 24),

                      // Time Row
                      _buildDetailRow(
                        icon: Icons.access_time_rounded,
                        iconColor: AppColors.textSecondary,
                        label: 'Time',
                        value: expense.time,
                      ),

                      if (expense.note != null &&
                          expense.note!.trim().isNotEmpty) ...[
                        const Divider(height: 24),
                        // Note Row
                        _buildDetailRow(
                          icon: Icons.notes_rounded,
                          iconColor: AppColors.textSecondary,
                          label: 'Note',
                          value: expense.note!,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Role Permissions Banner / Controls
                if (!isAdmin)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.visibility_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You have view-only access. Only room admin can edit or delete this expense.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  // Admin Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.editExpense,
                              arguments: expense.id,
                            );
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Expense'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _handleDelete(context, expense),
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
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

  Widget _buildDetailRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Widget? customValueWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              customValueWidget ??
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
