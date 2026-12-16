import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/collection_model.dart';
import '../models/expense_model.dart';
import '../models/room_model.dart';
import '../models/roommate_model.dart';
import '../services/firestore_service.dart';
import '../utils/formatters.dart';

class ExpenseRepository extends ChangeNotifier {
  // Singleton pattern for simple global access while supporting dependency injection
  static final ExpenseRepository _instance = ExpenseRepository._internal();
  factory ExpenseRepository() => _instance;

  static const String adminEmail = 'kmahesh10634@gmail.com';

  static const RoommateModel defaultAdmin = RoommateModel(
    id: 'user_mahesh',
    name: 'Mahesh',
    email: adminEmail,
    role: UserRole.admin,
    phone: '+91 98765 43210',
    password: 'mahesh1634',
  );

  ExpenseRepository._internal() {
    _expenses = <ExpenseModel>[];
    _collections = <CollectionModel>[];
    _room = RoomModel(
      id: 'room_101',
      name: 'Room 101',
      code: 'ROOM-101',
      address: '',
      createdAt: DateTime.now(),
      memberIds: ['user_mahesh'],
    );
    _roommates = [defaultAdmin];
    _currentUser = defaultAdmin;
    initFirebaseSync();
  }

  late List<ExpenseModel> _expenses;
  late List<CollectionModel> _collections;
  late RoomModel _room;
  late List<RoommateModel> _roommates;
  late RoommateModel _currentUser;
  bool _isFirebaseConnected = false;
  final FirestoreService _firestoreService = FirestoreService();

  bool get isFirebaseConnected => _isFirebaseConnected;

  // Initialize real-time synchronization with Cloud Firestore
  void initFirebaseSync() {
    if (!_firestoreService.isFirebaseAvailable) return;

    _isFirebaseConnected = true;

    // Ensure admin document is safely present in Cloud Firestore
    _firestoreService.ensureAdminExists(defaultAdmin);

    // Listen to real-time expenses directly from Cloud Firestore
    _firestoreService.getExpensesStream().listen((firestoreExpenses) {
      _expenses = List<ExpenseModel>.from(firestoreExpenses);
      notifyListeners();
    });

    // Listen to real-time money collections directly from Cloud Firestore
    _firestoreService.getCollectionsStream().listen((firestoreCollections) {
      _collections = List<CollectionModel>.from(firestoreCollections);
      notifyListeners();
    });

    // Listen to real-time roommates directly from Cloud Firestore
    _firestoreService.getRoommatesStream().listen((firestoreRoommates) {
      if (firestoreRoommates.isNotEmpty) {
        _roommates = List<RoommateModel>.from(firestoreRoommates);

        // Ensure administrator is always preserved in roommates list
        final adminIdx = _roommates.indexWhere(
          (r) => r.email.toLowerCase() == adminEmail,
        );
        if (adminIdx == -1) {
          _roommates.insert(0, defaultAdmin);
        } else {
          _roommates[adminIdx] = _roommates[adminIdx].copyWith(role: UserRole.admin);
        }

        // Keep active logged-in user in sync without downgrading permissions
        final activeEmail = FirebaseAuth.instance.currentUser?.email?.toLowerCase() ??
            _currentUser.email.toLowerCase();

        final match = _roommates.firstWhere(
          (r) => r.email.toLowerCase() == activeEmail,
          orElse: () => _currentUser.email.toLowerCase() == adminEmail
              ? defaultAdmin
              : _roommates.first,
        );

        _currentUser = match.email.toLowerCase() == adminEmail
            ? match.copyWith(role: UserRole.admin)
            : match;

        notifyListeners();
      }
    });

    // Listen to real-time room metadata from Cloud Firestore
    _firestoreService.getRoomStream().listen((firestoreRoom) {
      if (firestoreRoom != null) {
        _room = firestoreRoom;
        notifyListeners();
      }
    });
  }

  // Getters
  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);
  List<CollectionModel> get collections => List.unmodifiable(_collections);
  RoomModel get room => _room;
  List<RoommateModel> get roommates => List.unmodifiable(_roommates);
  RoommateModel get currentUser => _currentUser;

  // Unconditional admin verification for the system administrator
  bool get isAdmin {
    if (_currentUser.email.toLowerCase() == adminEmail) return true;
    if (Firebase.apps.isNotEmpty) {
      try {
        final authEmail = FirebaseAuth.instance.currentUser?.email?.toLowerCase();
        if (authEmail == adminEmail) return true;
      } catch (_) {}
    }
    return _currentUser.role == UserRole.admin;
  }

  UserRole get currentRole => isAdmin ? UserRole.admin : _currentUser.role;

  // Switch Role / User
  void switchUser(RoommateModel user) {
    if (user.email.toLowerCase() == adminEmail) {
      _currentUser = user.copyWith(role: UserRole.admin);
    } else {
      _currentUser = user;
    }
    notifyListeners();
  }

  void switchRole(UserRole role) {
    if (role == UserRole.admin) {
      _currentUser = _roommates.firstWhere(
        (r) => r.role == UserRole.admin,
        orElse: () => defaultAdmin,
      );
    } else {
      _currentUser = _roommates.firstWhere(
        (r) => r.role == UserRole.member,
        orElse: () => _roommates.last,
      );
    }
    notifyListeners();
  }

  // Persistent Session Keys
  static const String _keyIsLoggedIn = 'app_user_is_logged_in';
  static const String _keyUserEmail = 'app_user_email';
  static const String _keyUserName = 'app_user_name';
  static const String _keyUserId = 'app_user_id';
  static const String _keyUserRole = 'app_user_role';

  bool get isLoggedIn => _currentUser.email.isNotEmpty;

  // Persists the logged-in user session so app won't ask for login again
  Future<void> saveSession(RoommateModel user) async {
    switchUser(user);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserEmail, user.email);
      await prefs.setString(_keyUserName, user.name);
      await prefs.setString(_keyUserId, user.id);
      await prefs.setString(_keyUserRole, user.role.name);
    } catch (e) {
      debugPrint('Error saving persistent session: $e');
    }
  }

  // Checks if a persistent session exists across app restarts
  Future<bool> checkPersistentLogin() async {
    try {
      // 1. Check FirebaseAuth active user session
      if (Firebase.apps.isNotEmpty) {
        final authUser = FirebaseAuth.instance.currentUser;
        if (authUser != null && authUser.email != null && authUser.email!.isNotEmpty) {
          final email = authUser.email!.toLowerCase();
          _resolveAndSetUserByEmail(email);
          return true;
        }
      }

      // 2. Check local SharedPreferences session
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      if (isLoggedIn) {
        final email = prefs.getString(_keyUserEmail)?.toLowerCase();
        if (email != null && email.isNotEmpty) {
          _resolveAndSetUserByEmail(email);
          return true;
        }
      }
    } catch (e) {
      debugPrint('Error checking persistent login: $e');
    }
    return false;
  }

  void _resolveAndSetUserByEmail(String email) {
    if (email == adminEmail) {
      _currentUser = defaultAdmin;
    } else {
      final match = _roommates.firstWhere(
        (r) => r.email.toLowerCase() == email,
        orElse: () => RoommateModel(
          id: 'user_${email.hashCode}',
          name: email.split('@').first,
          email: email,
          role: UserRole.member,
        ),
      );
      _currentUser = match;
    }
    notifyListeners();
  }

  // Clears user session upon explicit logout
  Future<void> clearSession() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (e) {
      debugPrint('Firebase sign out notice: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.remove(_keyUserEmail);
      await prefs.remove(_keyUserName);
      await prefs.remove(_keyUserId);
      await prefs.remove(_keyUserRole);
    } catch (e) {
      debugPrint('Error clearing persistent session: $e');
    }

    _currentUser = const RoommateModel(
      id: 'unauthenticated',
      name: 'Guest',
      email: '',
      role: UserRole.member,
    );
    notifyListeners();
  }

  // CRUD Operations - Expenses (Admin Only for Add/Edit/Delete)
  bool addExpense(ExpenseModel expense) {
    if (!isAdmin) {
      return false; // Security gate
    }
    if (_isFirebaseConnected) {
      _firestoreService.addExpense(expense);
      return true;
    }
    _expenses.insert(0, expense);
    notifyListeners();
    return true;
  }

  bool updateExpense(ExpenseModel updated) {
    if (!isAdmin) {
      return false;
    }
    if (_isFirebaseConnected) {
      _firestoreService.updateExpense(updated);
      return true;
    }
    final index = _expenses.indexWhere((e) => e.id == updated.id);
    if (index != -1) {
      _expenses[index] = updated;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool deleteExpense(String id) {
    if (!isAdmin) {
      return false;
    }
    if (_isFirebaseConnected) {
      _firestoreService.deleteExpense(id);
      return true;
    }
    final initialLen = _expenses.length;
    _expenses.removeWhere((e) => e.id == id);
    if (_expenses.length != initialLen) {
      notifyListeners();
      return true;
    }
    return false;
  }

  ExpenseModel? getExpenseById(String id) {
    try {
      return _expenses.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // CRUD Operations - Money Collections from Roommates (Admin Only for Add/Edit/Delete)
  bool addCollection(CollectionModel collection) {
    if (!isAdmin) {
      return false; // Security gate
    }
    if (_isFirebaseConnected) {
      _firestoreService.addCollection(collection);
      return true;
    }
    _collections.insert(0, collection);
    notifyListeners();
    return true;
  }

  bool updateCollection(CollectionModel updated) {
    if (!isAdmin) {
      return false;
    }
    if (_isFirebaseConnected) {
      _firestoreService.updateCollection(updated);
      return true;
    }
    final index = _collections.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _collections[index] = updated;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool deleteCollection(String id) {
    if (!isAdmin) {
      return false;
    }
    if (_isFirebaseConnected) {
      _firestoreService.deleteCollection(id);
      return true;
    }
    final initialLen = _collections.length;
    _collections.removeWhere((c) => c.id == id);
    if (_collections.length != initialLen) {
      notifyListeners();
      return true;
    }
    return false;
  }

  CollectionModel? getCollectionById(String id) {
    try {
      return _collections.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // Roommate Operations (Admin Only)
  Future<bool> addRoommate(RoommateModel roommate) async {
    if (!isAdmin) {
      return false;
    }
    // Prevent duplicate email
    if (_roommates.any((r) => r.email.toLowerCase() == roommate.email.toLowerCase())) {
      return false;
    }

    // Provision user in Firebase Authentication using secondary app (keeps admin signed in)
    if (roommate.password != null && roommate.password!.isNotEmpty) {
      try {
        if (Firebase.apps.isNotEmpty) {
          final tempAppName = 'SecondaryAuth_${DateTime.now().millisecondsSinceEpoch}';
          final tempApp = await Firebase.initializeApp(
            name: tempAppName,
            options: Firebase.app().options,
          );
          final tempAuth = FirebaseAuth.instanceFor(app: tempApp);
          await tempAuth.createUserWithEmailAndPassword(
            email: roommate.email,
            password: roommate.password!,
          );
          await tempApp.delete();
        }
      } catch (authErr) {
        debugPrint('Firebase Auth roommate account creation notice: $authErr');
      }
    }

    if (_isFirebaseConnected) {
      await _firestoreService.addRoommate(roommate);
      return true;
    }
    _roommates.add(roommate);
    notifyListeners();
    return true;
  }

  bool updateRoommate(RoommateModel updated) {
    if (!isAdmin) {
      return false;
    }
    if (_isFirebaseConnected) {
      _firestoreService.updateRoommate(updated);
      return true;
    }
    final index = _roommates.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _roommates[index] = updated;
      if (_currentUser.id == updated.id) {
        _currentUser = updated;
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  bool deleteRoommate(String id) {
    if (!isAdmin) {
      return false;
    }
    // Cannot delete the last admin
    final target = getRoommateById(id);
    if (target != null && target.role == UserRole.admin) {
      final adminCount = _roommates.where((r) => r.role == UserRole.admin).length;
      if (adminCount <= 1) {
        return false;
      }
    }
    if (_isFirebaseConnected) {
      _firestoreService.deleteRoommate(id);
      return true;
    }
    final initialLen = _roommates.length;
    _roommates.removeWhere((r) => r.id == id);
    if (_roommates.length != initialLen) {
      if (_currentUser.id == id) {
        _currentUser = _roommates.first;
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  RoommateModel? getRoommateById(String id) {
    try {
      return _roommates.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  // Analytics & Balances

  // Total money collected from roommates
  double get totalCollected {
    return _collections.fold(0.0, (sum, c) => sum + c.amount);
  }

  // Total of all expenses ever recorded
  double get totalAllExpenses {
    return _expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  // Current balance remaining in the room pool fund
  double get balanceAmount {
    return totalCollected - totalAllExpenses;
  }

  // Today's expenses (Real-time current date)
  List<ExpenseModel> get todayExpenses {
    final now = DateTime.now();
    return _expenses.where((e) {
      return e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day;
    }).toList();
  }

  double get totalToday {
    return todayExpenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  // This month's expenses (Real-time current month)
  List<ExpenseModel> get thisMonthExpenses {
    final now = DateTime.now();
    return _expenses.where((e) {
      return e.date.year == now.year && e.date.month == now.month;
    }).toList();
  }

  double get totalThisMonth {
    return thisMonthExpenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  int get totalExpensesCount => _expenses.length;
  int get totalCollectionsCount => _collections.length;
  int get activeRoommatesCount => _roommates.length;

  double get averageDailyThisMonth {
    final now = DateTime.now();
    final days = now.day > 0 ? now.day : 1;
    return totalThisMonth / days;
  }

  // Roommate spending totals (Direct expenses paid)
  double getTotalPaidByMember(String memberName) {
    return _expenses
        .where((e) => e.paidBy.toLowerCase() == memberName.toLowerCase())
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // Roommate collections total (Money handed to pool)
  double getTotalCollectedByMember(String memberName) {
    return _collections
        .where((c) => c.roommateName.toLowerCase() == memberName.toLowerCase())
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double getTotalCollectedByMemberId(String id) {
    return _collections
        .where((c) => c.roommateId == id)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // Total contribution of a roommate = Money given to pool + expenses paid directly
  double getTotalContributedByMember(String memberName) {
    return getTotalCollectedByMember(memberName) + getTotalPaidByMember(memberName);
  }

  // Equal share per roommate of the total expenses
  double get equalSharePerMember {
    if (_roommates.isEmpty) return 0.0;
    return totalAllExpenses / _roommates.length;
  }

  // Net balance of each roommate (Total Contributed - Equal Share)
  double getMemberNetBalance(String memberName) {
    return getTotalContributedByMember(memberName) - equalSharePerMember;
  }

  // Category breakdown for current month
  Map<String, double> get categoryBreakdownThisMonth {
    final Map<String, double> map = {};
    for (final exp in thisMonthExpenses) {
      map[exp.category] = (map[exp.category] ?? 0.0) + exp.amount;
    }
    // Sort descending by amount
    final sortedEntries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sortedEntries);
  }

  // Category breakdown for specific month
  Map<String, double> getCategoryBreakdownForMonth(int year, int month) {
    final monthExpenses = _expenses.where((e) {
      return e.date.year == year && e.date.month == month;
    }).toList();

    final Map<String, double> map = {};
    for (final exp in monthExpenses) {
      map[exp.category] = (map[exp.category] ?? 0.0) + exp.amount;
    }
    final sortedEntries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sortedEntries);
  }

  // Monthly statistics helper (Original data only, 0 if no records)
  Map<String, dynamic> getMonthStats(int year, int month) {
    final monthExpenses = _expenses.where((e) {
      return e.date.year == year && e.date.month == month;
    }).toList();

    final total = monthExpenses.fold(0.0, (sum, item) => sum + item.amount);
    final count = monthExpenses.length;
    final highest = monthExpenses.isEmpty
        ? 0.0
        : monthExpenses.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
    final lowest = monthExpenses.isEmpty
        ? 0.0
        : monthExpenses.map((e) => e.amount).reduce((a, b) => a < b ? a : b);

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final avgDaily = count > 0 ? (total / daysInMonth) : 0.0;

    return {
      'total': total,
      'count': count,
      'highest': highest,
      'lowest': lowest,
      'avgDaily': avgDaily,
      'expenses': monthExpenses,
    };
  }

  // Filtering function for search and filter bottom sheet
  List<ExpenseModel> filterExpenses({
    String? query,
    String? category,
    String? paidBy,
    String? dateFilter,
    DateTime? customDate,
  }) {
    return _expenses.where((expense) {
      // Query filter
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final matchesName = expense.expenseName.toLowerCase().contains(q);
        final matchesCategory = expense.category.toLowerCase().contains(q);
        final matchesPaidBy = expense.paidBy.toLowerCase().contains(q);
        final matchesNote = expense.note?.toLowerCase().contains(q) ?? false;
        if (!matchesName && !matchesCategory && !matchesPaidBy && !matchesNote) {
          return false;
        }
      }

      // Category filter
      if (category != null && category.isNotEmpty && category != 'All') {
        if (expense.category.toLowerCase() != category.toLowerCase()) {
          return false;
        }
      }

      // Paid By filter
      if (paidBy != null && paidBy.isNotEmpty && paidBy != 'All') {
        if (expense.paidBy.toLowerCase() != paidBy.toLowerCase()) {
          return false;
        }
      }

      // Date filter
      if (dateFilter != null && dateFilter.isNotEmpty && dateFilter != 'All') {
        final expenseDate = DateTime(
          expense.date.year,
          expense.date.month,
          expense.date.day,
        );
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        switch (dateFilter) {
          case 'Today':
            if (expenseDate != today) return false;
            break;
          case 'Yesterday':
            final yesterday = today.subtract(const Duration(days: 1));
            if (expenseDate != yesterday) return false;
            break;
          case 'This Week':
            final sevenDaysAgo = today.subtract(const Duration(days: 7));
            if (expenseDate.isBefore(sevenDaysAgo) || expenseDate.isAfter(today)) {
              return false;
            }
            break;
          case 'This Month':
            if (expense.date.year != now.year ||
                expense.date.month != now.month) {
              return false;
            }
            break;
          case 'Custom Date':
            if (customDate != null) {
              final target = DateTime(
                customDate.year,
                customDate.month,
                customDate.day,
              );
              if (expenseDate != target) return false;
            }
            break;
        }
      }

      return true;
    }).toList();
  }

  // Clear all local expenses
  void clearAllExpenses() {
    _expenses.clear();
    _collections.clear();
    notifyListeners();
  }

  // Generates clean textual financial summary of the room
  String generateSummaryReport() {
    final now = DateTime.now();
    final buffer = StringBuffer();
    buffer.writeln('🏠 ${_room.name} (${_room.code})');
    buffer.writeln('📅 Room Financial & Balance Report: ${AppDateFormatter.formatMonthYear(now)}');
    buffer.writeln('----------------------------------------');
    buffer.writeln('Total Money Collected: ₹${totalCollected.toStringAsFixed(0)}');
    buffer.writeln('Total Expenses Incurred: ₹${totalAllExpenses.toStringAsFixed(0)}');
    buffer.writeln('Current Pool Balance: ₹${balanceAmount.toStringAsFixed(0)}');
    buffer.writeln('Equal Share per Roommate: ₹${equalSharePerMember.toStringAsFixed(0)}');
    buffer.writeln('----------------------------------------');
    buffer.writeln('Total This Month Expenses: ₹${totalThisMonth.toStringAsFixed(0)}');
    buffer.writeln('Total Today Expenses: ₹${totalToday.toStringAsFixed(0)}');
    buffer.writeln('\n💰 Roommate Collections & Balances:');
    for (final rm in _roommates) {
      final collected = getTotalCollectedByMember(rm.name);
      final paid = getTotalPaidByMember(rm.name);
      final net = getMemberNetBalance(rm.name);
      final status = net >= 0 ? '+₹${net.toStringAsFixed(0)} (Receives)' : '-₹${(-net).toStringAsFixed(0)} (Owes)';
      buffer.writeln('• ${rm.name}: Collected: ₹${collected.toStringAsFixed(0)} | Paid: ₹${paid.toStringAsFixed(0)} | Net: $status');
    }
    buffer.writeln('----------------------------------------');
    buffer.writeln('Generated via Room Expense App');
    buffer.writeln('Developed by MAHESH K | CHIMERA TECH');
    return buffer.toString();
  }
}
