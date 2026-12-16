import 'package:flutter/material.dart';
import '../../models/collection_model.dart';
import '../../models/roommate_model.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/primary_button.dart';

class CollectionFormSheet extends StatefulWidget {
  final CollectionModel? collection; // null when adding, populated when editing

  const CollectionFormSheet({
    super.key,
    this.collection,
  });

  static Future<bool?> show(BuildContext context, {CollectionModel? collection}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CollectionFormSheet(collection: collection),
    );
  }

  @override
  State<CollectionFormSheet> createState() => _CollectionFormSheetState();
}

class _CollectionFormSheetState extends State<CollectionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final ExpenseRepository _repo = ExpenseRepository();

  late TextEditingController _amountController;
  late TextEditingController _noteController;
  RoommateModel? _selectedRoommate;
  late DateTime _selectedDate;
  bool _isSaving = false;

  bool get isEditing => widget.collection != null;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.collection != null ? widget.collection!.amount.toStringAsFixed(0) : '',
    );
    _noteController = TextEditingController(
      text: widget.collection?.note ?? '',
    );
    _selectedDate = widget.collection?.date ?? DateTime.now();

    // Set initial roommate
    if (widget.collection != null) {
      _selectedRoommate = _repo.roommates.firstWhere(
        (r) => r.id == widget.collection!.roommateId || r.name == widget.collection!.roommateName,
        orElse: () => _repo.roommates.first,
      );
    } else if (_repo.roommates.isNotEmpty) {
      _selectedRoommate = _repo.roommates.first;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoommate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a roommate'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final amount = double.parse(_amountController.text.trim());
    final note = _noteController.text.trim().isNotEmpty
        ? _noteController.text.trim()
        : null;

    if (isEditing) {
      final updated = widget.collection!.copyWith(
        roommateId: _selectedRoommate!.id,
        roommateName: _selectedRoommate!.name,
        amount: amount,
        date: _selectedDate,
        note: note,
        collectedBy: _repo.currentUser.name,
      );
      final success = _repo.updateCollection(updated);
      setState(() => _isSaving = false);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Collection from ${_selectedRoommate!.name} updated!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } else {
      final newCollection = CollectionModel(
        id: 'col_${DateTime.now().millisecondsSinceEpoch}',
        roommateId: _selectedRoommate!.id,
        roommateName: _selectedRoommate!.name,
        amount: amount,
        date: _selectedDate,
        note: note,
        collectedBy: _repo.currentUser.name,
        createdAt: DateTime.now(),
      );
      final success = _repo.addCollection(newCollection);
      setState(() => _isSaving = false);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Collected ₹${amount.toStringAsFixed(0)} from ${_selectedRoommate!.name}!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roommates = _repo.roommates;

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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top drag handle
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

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.success,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isEditing ? 'Edit Money Collection' : 'Record Money Collection',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Roommate Selector
              const Text(
                'Collected From Roommate *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (roommates.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('No roommates registered yet.'),
                )
              else
                DropdownButtonFormField<RoommateModel>(
                  initialValue: _selectedRoommate,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                  items: roommates.map((rm) {
                    return DropdownMenuItem<RoommateModel>(
                      value: rm,
                      child: Text('${rm.name} (${rm.role.label})'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedRoommate = val);
                    }
                  },
                ),
              const SizedBox(height: 16),

              // Amount Field
              const Text(
                'Amount Collected (₹) *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter collection amount';
                  }
                  final num = double.tryParse(val.trim());
                  if (num == null || num <= 0) {
                    return 'Please enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date Picker Field
              const Text(
                'Date of Collection *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 10),
                          Text(
                            AppDateFormatter.formatFull(_selectedDate),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Purpose / Note Field
              const Text(
                'Purpose / Note (Optional)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.notes_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 26),

              // Submit Action
              PrimaryButton(
                label: isEditing ? 'Update Collection' : 'Record Collection',
                isLoading: _isSaving,
                onPressed: _handleSave,
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
