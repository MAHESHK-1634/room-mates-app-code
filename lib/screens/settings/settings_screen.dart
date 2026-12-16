import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/routes.dart';
import '../../repositories/expense_repository.dart';
import '../../utils/constants.dart';
import '../../widgets/role_badge.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  void _handleSyncData(ExpenseRepository repo) {
    repo.initFirebaseSync();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Synchronized with Firebase Cloud Firestore!'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleCopyReport(ExpenseRepository repo) {
    final report = repo.generateSummaryReport();
    Clipboard.setData(ClipboardData(text: report));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Room Expense report copied to clipboard!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAppDetailsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
            SizedBox(width: 10),
            Text('Room Expense'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bachelor Room Expense Manager',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8),
            Text(
              'A modern, clean, mobile application for managing shared room expenses and roommate contributions in real-time.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
            ),
            SizedBox(height: 12),
            Text(
              'Features:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              '• Role-Based Access: Admin (Full CRUD) & Roommate (View-Only)\n• Firebase Cloud Firestore Real-time Sync\n• Expense analytics & category tracking\n• Safe account management',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
            ),
            Divider(height: 22),
            Row(
              children: [
                Icon(Icons.code_rounded, size: 16, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Developed by:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                SizedBox(width: 6),
                Text(
                  'MAHESH K',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.business_rounded, size: 16, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Company:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                SizedBox(width: 6),
                Text(
                  'CHIMERA TECH',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
              ],
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to log out of Room Expense?',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ExpenseRepository().clearSession();
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExpenseRepository();

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final currentUser = repo.currentUser;
        final isAdmin = repo.isAdmin;
        final room = repo.room;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Settings'),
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
                // SECTION: ACCOUNT
                _buildSectionHeader('ACCOUNT & ROLE'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _boxDecoration(),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: isAdmin
                                ? AppColors.primary
                                : AppColors.primaryLight.withAlpha(40),
                            child: Text(
                              currentUser.initials,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isAdmin
                                    ? Colors.white
                                    : AppColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentUser.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentUser.email,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RoleBadge(role: repo.currentRole),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Role description badge based on user
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isAdmin
                              ? AppColors.primary.withAlpha(15)
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isAdmin
                                ? AppColors.primary.withAlpha(35)
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isAdmin
                                  ? Icons.admin_panel_settings_rounded
                                  : Icons.visibility_rounded,
                              color: isAdmin
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isAdmin
                                    ? 'Administrator Privileges: You have full access to add, edit, and delete expenses and manage room members.'
                                    : 'Roommate Privileges: You have view-only access to expenses, room member contributions, and financial summaries.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isAdmin
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // SECTION: ROOM
                _buildSectionHeader('ROOM INFORMATION'),
                Container(
                  decoration: _boxDecoration(),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.home_work_outlined,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text(
                          'Room Name',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          room.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.tag_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text(
                          'Room Code',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          room.code,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.group_outlined,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text(
                          'Room Members',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          isAdmin
                              ? 'Manage roommates & login accounts'
                              : 'View member contributions',
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${repo.roommates.length} Members',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.roommates);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // SECTION: PREFERENCES
                _buildSectionHeader('PREFERENCES & REPORTS'),
                Container(
                  decoration: _boxDecoration(),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(
                          Icons.currency_rupee_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: Text(
                          'Currency',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          '₹ INR',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text(
                          'Expense Notifications',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: const Text(
                          'Notify when a roommate adds an expense',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        value: _notificationsEnabled,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() => _notificationsEnabled = val);
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.content_copy_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text(
                          'Copy Financial Report',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: const Text(
                          'Copy month summary & contributions to clipboard',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                        onTap: () => _handleCopyReport(repo),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // SECTION: APPLICATION
                _buildSectionHeader('APPLICATION'),
                Container(
                  decoration: _boxDecoration(),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text(
                          'About Room Expense',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                        onTap: _showAppDetailsDialog,
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(
                          Icons.phonelink_setup_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: Text(
                          'Version',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          '1.0.0 (Production)',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(
                          Icons.code_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: Text(
                          'Developed By',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          'MAHESH K',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(
                          Icons.business_rounded,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          'Company',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          'CHIMERA TECH',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.sync_rounded,
                          color: AppColors.primary,
                        ),
                        title: const Text(
                          'Sync with Firebase',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        subtitle: const Text(
                          'Refresh real-time data from Cloud Firestore',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                        onTap: () => _handleSyncData(repo),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // LOGOUT BUTTON
                OutlinedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    side: const BorderSide(color: AppColors.errorLight, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Developer & Company Branding Footer
                const Center(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.code_rounded, size: 14, color: AppColors.textMuted),
                          SizedBox(width: 6),
                          Text(
                            'Developed by MAHESH K',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.business_rounded, size: 13, color: AppColors.primary),
                          SizedBox(width: 5),
                          Text(
                            'CHIMERA TECH',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    );
  }
}
