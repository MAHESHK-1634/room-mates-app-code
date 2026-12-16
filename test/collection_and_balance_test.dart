import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:room_expense/models/collection_model.dart';
import 'package:room_expense/models/expense_model.dart';
import 'package:room_expense/models/roommate_model.dart';
import 'package:room_expense/repositories/expense_repository.dart';

void main() {
  group('Money Collection & Pool Balance Tests', () {
    test('CollectionModel serialization and copyWith', () {
      final now = DateTime(2026, 10, 6, 14, 30);
      final item = CollectionModel(
        id: 'col_123',
        roommateId: 'user_1',
        roommateName: 'Karthik',
        amount: 2500.0,
        date: now,
        note: 'Monthly Maintenance & Grocery pool',
        collectedBy: 'Mahesh',
        createdAt: now,
      );

      final map = item.toMap();
      expect(map['id'], 'col_123');
      expect(map['roommateName'], 'Karthik');
      expect(map['amount'], 2500.0);

      final fromMap = CollectionModel.fromMap(map);
      expect(fromMap.id, 'col_123');
      expect(fromMap.roommateName, 'Karthik');
      expect(fromMap.amount, 2500.0);

      final updated = fromMap.copyWith(amount: 3000.0);
      expect(updated.amount, 3000.0);
      expect(updated.roommateName, 'Karthik');
    });

    test('Repository Pool Balance calculation & Admin gating', () {
      final repo = ExpenseRepository();
      repo.clearAllExpenses();

      // Verify initial state
      expect(repo.totalCollected, 0.0);
      expect(repo.totalAllExpenses, 0.0);
      expect(repo.balanceAmount, 0.0);

      final now = DateTime.now();

      // Add collection as Admin
      expect(repo.isAdmin, true);
      final col1 = CollectionModel(
        id: 'col_1',
        roommateId: 'user_1',
        roommateName: 'Mahesh',
        amount: 5000.0,
        date: now,
        collectedBy: 'Mahesh',
        createdAt: now,
      );
      final addedCol = repo.addCollection(col1);
      expect(addedCol, true);
      expect(repo.totalCollected, 5000.0);
      expect(repo.balanceAmount, 5000.0);

      // Add expense
      final exp1 = ExpenseModel(
        id: 'exp_1',
        expenseName: 'Groceries & Provisions',
        amount: 2000.0,
        category: 'Groceries',
        paidBy: 'Mahesh',
        paidByUserId: 'user_mahesh',
        date: now,
        time: '12:00 PM',
        createdAt: now,
      );
      final addedExp = repo.addExpense(exp1);
      expect(addedExp, true);
      expect(repo.totalAllExpenses, 2000.0);

      // Remaining balance = 5000 - 2000 = 3000
      expect(repo.balanceAmount, 3000.0);

      // Test Non-Admin security rejection
      repo.switchUser(
        const RoommateModel(
          id: 'user_roommate',
          name: 'Regular Roommate',
          email: 'roommate@test.com',
          role: UserRole.member,
        ),
      );
      expect(repo.isAdmin, false);

      // Non-admin attempt to add collection must fail
      final col2 = CollectionModel(
        id: 'col_2',
        roommateId: 'user_roommate',
        roommateName: 'Regular Roommate',
        amount: 1000.0,
        date: now,
        collectedBy: 'Regular Roommate',
        createdAt: now,
      );
      final nonAdminColAdd = repo.addCollection(col2);
      expect(nonAdminColAdd, false);
      expect(repo.totalCollected, 5000.0); // Unchanged

      // Non-admin attempt to add expense must fail
      final exp2 = ExpenseModel(
        id: 'exp_2',
        expenseName: 'Hacked Expense',
        amount: 500.0,
        category: 'Food',
        paidBy: 'Regular Roommate',
        paidByUserId: 'user_roommate',
        date: now,
        time: '01:00 PM',
        createdAt: now,
      );
      final nonAdminExpAdd = repo.addExpense(exp2);
      expect(nonAdminExpAdd, false);
      expect(repo.totalAllExpenses, 2000.0); // Unchanged

      // Restore Admin
      repo.switchUser(ExpenseRepository.defaultAdmin);
      expect(repo.isAdmin, true);
    });

    test('Persistent Login Session save, restore, and logout flow', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ExpenseRepository();

      // Clear any prior session
      await repo.clearSession();
      expect(repo.isLoggedIn, false);

      // Verify checkPersistentLogin returns false when logged out
      final noSession = await repo.checkPersistentLogin();
      expect(noSession, false);

      // Simulate Admin login
      const adminUser = ExpenseRepository.defaultAdmin;
      await repo.saveSession(adminUser);
      expect(repo.isLoggedIn, true);
      expect(repo.isAdmin, true);
      expect(repo.currentUser.email, 'kmahesh10634@gmail.com');

      // Simulate app restart: switch to temp unauthenticated and checkPersistentLogin
      await repo.checkPersistentLogin();
      expect(repo.isLoggedIn, true);
      expect(repo.isAdmin, true);

      // Simulate Logout
      await repo.clearSession();
      expect(repo.isLoggedIn, false);

      // Next app launch after logout must NOT auto-login
      final afterLogoutCheck = await repo.checkPersistentLogin();
      expect(afterLogoutCheck, false);
      expect(repo.isLoggedIn, false);
    });
  });
}
