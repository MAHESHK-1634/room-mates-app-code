import 'package:flutter/material.dart';
import '../models/roommate_model.dart';
import '../utils/constants.dart';

class RoleBadge extends StatelessWidget {
  final UserRole role;
  final bool isCompact;
  final VoidCallback? onTap;

  const RoleBadge({
    super.key,
    required this.role,
    this.isCompact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == UserRole.admin;
    final bg = isAdmin ? AppColors.primary : AppColors.surfaceVariant;
    final fg = isAdmin ? Colors.white : AppColors.textSecondary;
    final border = isAdmin ? Colors.transparent : AppColors.border;

    Widget badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 10,
        vertical: isCompact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.shield_rounded : Icons.person_outline_rounded,
            size: isCompact ? 12 : 14,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            role.label.toUpperCase(),
            style: TextStyle(
              color: fg,
              fontSize: isCompact ? 10 : 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: badge,
      );
    }
    return badge;
  }
}
