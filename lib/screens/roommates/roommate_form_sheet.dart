import 'package:flutter/material.dart';
import '../../models/roommate_model.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../widgets/primary_button.dart';

class RoommateFormSheet extends StatefulWidget {
  final RoommateModel? roommate; // null when adding, populated when editing

  const RoommateFormSheet({
    super.key,
    this.roommate,
  });

  static Future<bool?> show(BuildContext context, {RoommateModel? roommate}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RoommateFormSheet(roommate: roommate),
    );
  }

  @override
  State<RoommateFormSheet> createState() => _RoommateFormSheetState();
}

class _RoommateFormSheetState extends State<RoommateFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _phoneController;
  late UserRole _selectedRole;

  bool _obscurePassword = true;
  bool _isSaving = false;
  final ExpenseRepository _repo = ExpenseRepository();

  bool get isEditing => widget.roommate != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.roommate?.name ?? '');
    _emailController = TextEditingController(text: widget.roommate?.email ?? '');
    _passwordController = TextEditingController(text: widget.roommate?.password ?? '');
    _phoneController = TextEditingController(text: widget.roommate?.phone ?? '');
    _selectedRole = widget.roommate?.role ?? UserRole.member;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim().isNotEmpty
        ? _phoneController.text.trim()
        : null;

    if (isEditing) {
      final updated = widget.roommate!.copyWith(
        name: name,
        email: email,
        phone: phone,
        role: _selectedRole,
        password: password.isNotEmpty ? password : widget.roommate?.password,
      );
      final success = _repo.updateRoommate(updated);
      setState(() => _isSaving = false);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Roommate "$name" updated!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } else {
      final newRoommate = RoommateModel(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        role: _selectedRole,
        password: password,
      );
      final success = await _repo.addRoommate(newRoommate);
      setState(() => _isSaving = false);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Roommate "$name" added with login credentials!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not add roommate. Email might already exist.'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  Text(
                    isEditing ? 'Edit Roommate' : 'Add New Roommate',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Name Field
              const Text(
                'Full Name *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter roommate name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email Field
              const Text(
                'Email Address *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.email_outlined, size: 20),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter email address';
                  }
                  if (!val.contains('@') || !val.contains('.')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Login Password Field
              Text(
                isEditing ? 'Login Password (Optional)' : 'Login Password *',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (val) {
                  if (!isEditing && (val == null || val.trim().isEmpty)) {
                    return 'Please set a login password';
                  }
                  if (val != null && val.trim().isNotEmpty && val.trim().length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone Field (Optional)
              const Text(
                'Phone Number (Optional)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 20),

              // Role Selector
              const Text(
                'Room Role *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_outline, size: 16),
                          SizedBox(width: 6),
                          Text('Member (View Only)'),
                        ],
                      ),
                      selected: _selectedRole == UserRole.member,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedRole = UserRole.member);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shield_outlined, size: 16),
                          SizedBox(width: 6),
                          Text('Admin (Manager)'),
                        ],
                      ),
                      selected: _selectedRole == UserRole.admin,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedRole = UserRole.admin);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Primary Action Button
              PrimaryButton(
                label: isEditing ? 'Update Roommate' : 'Add Roommate',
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
