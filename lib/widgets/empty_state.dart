import 'package:flutter/material.dart';
import '../utils/constants.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.receipt_long_rounded,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  factory EmptyState.noExpenses({VoidCallback? onAdd}) {
    return EmptyState(
      title: 'No expenses found',
      message: 'Expenses added to the room will appear here.',
      icon: Icons.receipt_long_outlined,
      actionLabel: onAdd != null ? '+ Add Expense' : null,
      onAction: onAdd,
    );
  }

  factory EmptyState.noSearchResults({VoidCallback? onClear}) {
    return EmptyState(
      title: 'No matching expenses',
      message: 'Try changing your search query or adjusting your filters.',
      icon: Icons.search_off_rounded,
      actionLabel: onClear != null ? 'Reset Filters' : null,
      onAction: onClear,
    );
  }

  factory EmptyState.error({required VoidCallback onRetry}) {
    return EmptyState(
      title: 'Something went wrong',
      message: 'Unable to load room expenses. Please try again.',
      icon: Icons.error_outline_rounded,
      actionLabel: 'Retry',
      onAction: onRetry,
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isError
                    ? AppColors.errorLight
                    : AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: isError ? AppColors.error : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      isError ? AppColors.error : AppColors.primary,
                  side: BorderSide(
                    color: isError ? AppColors.error : AppColors.primary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
