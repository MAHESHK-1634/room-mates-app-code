import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/collection_model.dart';
import '../models/expense_model.dart';
import '../models/room_model.dart';
import '../models/roommate_model.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  static const String defaultRoomId = 'room_101';

  bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore? get _firestore {
    if (!isFirebaseAvailable) return null;
    return FirebaseFirestore.instance;
  }

  DocumentReference<Map<String, dynamic>>? get _roomDoc {
    final fs = _firestore;
    if (fs == null) return null;
    return fs.collection('rooms').doc(defaultRoomId);
  }

  CollectionReference<Map<String, dynamic>>? get _expensesCollection {
    final doc = _roomDoc;
    if (doc == null) return null;
    return doc.collection('expenses');
  }

  CollectionReference<Map<String, dynamic>>? get _roommatesCollection {
    final doc = _roomDoc;
    if (doc == null) return null;
    return doc.collection('roommates');
  }

  CollectionReference<Map<String, dynamic>>? get _collectionsCollection {
    final doc = _roomDoc;
    if (doc == null) return null;
    return doc.collection('collections');
  }

  // Stream of expenses directly from Firebase Firestore
  Stream<List<ExpenseModel>> getExpensesStream() {
    final collection = _expensesCollection;
    if (collection == null) {
      return Stream.value([]);
    }

    return collection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ExpenseModel.fromMap(data);
      }).toList();
    }).handleError((error) {
      debugPrint('Firestore expenses error: $error');
      return <ExpenseModel>[];
    });
  }

  // Stream of roommates directly from Firebase Firestore
  Stream<List<RoommateModel>> getRoommatesStream() {
    final collection = _roommatesCollection;
    if (collection == null) {
      return Stream.value([]);
    }

    return collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return RoommateModel.fromMap(data);
      }).toList();
    }).handleError((error) {
      debugPrint('Firestore roommates error: $error');
      return <RoommateModel>[];
    });
  }

  // Stream of money collections directly from Firebase Firestore
  Stream<List<CollectionModel>> getCollectionsStream() {
    final collection = _collectionsCollection;
    if (collection == null) {
      return Stream.value([]);
    }

    return collection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return CollectionModel.fromMap(data);
      }).toList();
    }).handleError((error) {
      debugPrint('Firestore collections error: $error');
      return <CollectionModel>[];
    });
  }

  // Stream of room metadata from Firebase Firestore
  Stream<RoomModel?> getRoomStream() {
    final doc = _roomDoc;
    if (doc == null) {
      return Stream.value(null);
    }

    return doc.snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      final data = snapshot.data()!;
      data['id'] = snapshot.id;
      return RoomModel.fromMap(data);
    }).handleError((error) {
      debugPrint('Firestore room error: $error');
      return null;
    });
  }

  // Add expense to Firestore
  Future<bool> addExpense(ExpenseModel expense) async {
    final collection = _expensesCollection;
    if (collection == null) return false;

    try {
      final docId = expense.id.isNotEmpty
          ? expense.id
          : collection.doc().id;
      final map = expense.toMap();
      map['id'] = docId;
      await collection.doc(docId).set(map);
      return true;
    } catch (e) {
      debugPrint('Error adding expense to Firestore: $e');
      return false;
    }
  }

  // Update expense in Firestore
  Future<bool> updateExpense(ExpenseModel expense) async {
    final collection = _expensesCollection;
    if (collection == null) return false;

    try {
      await collection.doc(expense.id).update(expense.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating expense in Firestore: $e');
      return false;
    }
  }

  // Delete expense from Firestore
  Future<bool> deleteExpense(String expenseId) async {
    final collection = _expensesCollection;
    if (collection == null) return false;

    try {
      await collection.doc(expenseId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting expense in Firestore: $e');
      return false;
    }
  }

  // Add roommate to Firestore
  Future<bool> addRoommate(RoommateModel roommate) async {
    final collection = _roommatesCollection;
    if (collection == null) return false;

    try {
      final docId = roommate.id.isNotEmpty
          ? roommate.id
          : collection.doc().id;
      final map = roommate.toMap();
      map['id'] = docId;
      await collection.doc(docId).set(map);
      return true;
    } catch (e) {
      debugPrint('Error adding roommate to Firestore: $e');
      return false;
    }
  }

  // Update roommate in Firestore
  Future<bool> updateRoommate(RoommateModel roommate) async {
    final collection = _roommatesCollection;
    if (collection == null) return false;

    try {
      await collection.doc(roommate.id).update(roommate.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating roommate in Firestore: $e');
      return false;
    }
  }

  // Delete roommate from Firestore
  Future<bool> deleteRoommate(String roommateId) async {
    final collection = _roommatesCollection;
    if (collection == null) return false;

    try {
      await collection.doc(roommateId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting roommate in Firestore: $e');
      return false;
    }
  }

  // Add money collection record to Firestore
  Future<bool> addCollection(CollectionModel collectionModel) async {
    final collection = _collectionsCollection;
    if (collection == null) return false;

    try {
      final docId = collectionModel.id.isNotEmpty
          ? collectionModel.id
          : collection.doc().id;
      final map = collectionModel.toMap();
      map['id'] = docId;
      await collection.doc(docId).set(map);
      return true;
    } catch (e) {
      debugPrint('Error adding collection to Firestore: $e');
      return false;
    }
  }

  // Update money collection record in Firestore
  Future<bool> updateCollection(CollectionModel collectionModel) async {
    final collection = _collectionsCollection;
    if (collection == null) return false;

    try {
      await collection.doc(collectionModel.id).update(collectionModel.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating collection in Firestore: $e');
      return false;
    }
  }

  // Delete money collection record from Firestore
  Future<bool> deleteCollection(String collectionId) async {
    final collection = _collectionsCollection;
    if (collection == null) return false;

    try {
      await collection.doc(collectionId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting collection in Firestore: $e');
      return false;
    }
  }

  // Initializes room document if not present
  Future<void> ensureRoomExists(RoomModel room) async {
    final doc = _roomDoc;
    if (doc == null) return;
    try {
      final snapshot = await doc.get();
      if (!snapshot.exists) {
        await doc.set(room.toMap());
      }
    } catch (e) {
      debugPrint('Error ensuring room in Firestore: $e');
    }
  }

  // Ensures administrator exists in Firestore roommates collection
  Future<void> ensureAdminExists(RoommateModel admin) async {
    final collection = _roommatesCollection;
    if (collection == null) return;
    try {
      final doc = await collection.doc(admin.id).get();
      if (!doc.exists) {
        await collection.doc(admin.id).set(admin.toMap());
      }
    } catch (e) {
      debugPrint('Error ensuring admin in Firestore: $e');
    }
  }
}
