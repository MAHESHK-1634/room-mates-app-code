# Room Expense — Bachelor Room Expense Manager

A clean, modern, Material 3 Flutter mobile application for managing shared bachelor room expenses, roommate money collections, pool balances, and monthly financial summaries with real-time **Firebase Cloud Firestore** synchronization.

**Developed by:** MAHESH K  
**Company:** CHIMERA TECH  

---

## Key Features

### 1. Financial Overview & Pool Balance Tracking
- **Current Pool Balance**: Real-time calculation of `Total Collected - Total Expenses` with **Surplus** / **Deficit** status indicators.
- **Today & Monthly Totals**: Live tracking of daily spending, monthly expenditure, average daily spend, and transaction counts.
- **Equal Share & Net Balances**: Automatically computes equal share per roommate and each member's net contribution (`Collected + Paid Directly - Equal Share`).
- **Indian Currency Formatting (`₹ INR`)**: Standard `en_IN` formatting across all screens (e.g., `₹60`, `₹1,250`, `₹12,500`, `₹1,25,000`).

### 2. Role-Based Access Control (Admin vs. Roommate)
- **Administrator**:
  - Full CRUD access for **Expenses** (Add, Edit, Delete).
  - Full CRUD access for **Money Collections** from roommates.
  - Manage **Roommates** (Add new roommates with email & login password, Edit details, Remove members).
  - Contextual Floating Action Button (`+ Add Expense`, `Collect Money`, `Add Roommate`) across tabs.
- **Roommate / Member (View-Only)**:
  - Read-only access to the Dashboard, All Expenses, Expense Details, Fund & Balances, Monthly Summary, and Roommates list.
  - Management actions (Add / Edit / Delete) are automatically hidden in the UI and gated in `ExpenseRepository` (and backed by `firestore.rules`).

### 3. Expense Management, Search & Filtering
- **Grouped Expense List**: Expenses grouped chronologically by date (`TODAY`, `YESTERDAY`, `DD MMM YYYY`) with per-day subtotals and a live filtered total bar.
- **Search & Multi-Filter Sheet**: Search by expense name, category, payer, or note; filter by date range (`Today`, `Yesterday`, `This Week`, `This Month`, `Custom Date`), category, and payer.
- **10 Predefined Categories**: `Food`, `Groceries`, `Electricity`, `Water`, `Internet`, `Gas`, `Rent`, `Maintenance`, `Travel`, and `Other` with dedicated icons and colors.

### 4. Analytics & Reporting
- **Expense Analytics**: Monthly spending breakdown by category with percentage share progress bars.
- **Past Months History**: 6-month selector with total spend, item count, daily average, highest expense, and lowest expense.
- **Shareable Text Report**: Copy a formatted monthly financial and roommate balance report directly to the clipboard from **Settings**.

### 5. Persistent Authentication
- Powered by **Firebase Authentication** and **SharedPreferences**.
- Users stay signed in across app restarts and are only prompted for login credentials again after explicitly tapping **Logout** in Settings.

---

## Tech Stack

- **Framework**: Flutter (Material 3)
- **Language**: Dart (`sdk: ^3.12.2`)
- **Backend & Auth**:
  - `firebase_core` (`^4.15.0`)
  - `firebase_auth` (`^6.7.0`)
  - `cloud_firestore` (`^6.10.0`)
- **Local Persistence & Formatting**:
  - `shared_preferences` (`^2.5.6`)
  - `intl` (`^0.20.3`)

---

## Project Structure

```text
lib/
├── main.dart                         # App entry point & Firebase initialization
├── firebase_options.dart             # Firebase platform configuration
├── app/
│   ├── app.dart                      # MaterialApp root & theme wiring
│   ├── routes.dart                   # Named routes & Admin route guards
│   └── theme.dart                    # Centralized Material 3 light theme
├── models/
│   ├── expense_model.dart            # Expense data model & serialization
│   ├── collection_model.dart         # Roommate money collection model
│   ├── roommate_model.dart         # Roommate model & UserRole enum
│   └── room_model.dart               # Room metadata model
├── services/
│   └── firestore_service.dart        # Cloud Firestore streams & CRUD operations
├── repositories/
│   └── expense_repository.dart       # ChangeNotifier state, auth session & business logic
├── screens/
│   ├── splash/                       # Splash screen with persistent session check
│   ├── auth/                         # Clean Firebase login screen
│   ├── dashboard/                    # Main bottom-nav shell & Home overview tab
│   ├── expenses/                     # List, filter sheet, details, add & edit forms
│   ├── collections/                  # Admin bottom sheet for recording pool collections
│   ├── summary/                      # Fund & Balances, Room Summary & Monthly Summary
│   ├── roommates/                    # Roommate list & Admin add/edit form sheet
│   └── settings/                     # Role info, report copy, sync & logout
├── widgets/                          # Reusable UI cards, badges, chips & dialogs
└── utils/
    ├── constants.dart                # AppColors & AppCategories
    └── formatters.dart               # CurrencyFormatter (INR) & AppDateFormatter
```

---

## Cloud Firestore Data Structure

All room records are stored under `rooms/room_101`:

- `rooms/room_101` — Room details (`name`, `code`, `address`, `createdAt`, `memberIds`)
- `rooms/room_101/expenses/{expenseId}` — Expense records (`expenseName`, `amount`, `category`, `paidBy`, `paidByUserId`, `date`, `time`, `note`, `createdAt`, `updatedAt`, `createdBy`, `updatedBy`)
- `rooms/room_101/collections/{collectionId}` — Pool money collections (`roommateId`, `roommateName`, `amount`, `date`, `note`, `collectedBy`, `createdAt`)
- `rooms/room_101/roommates/{roommateId}` — Room member profiles (`name`, `email`, `role`, `phone`, `avatarUrl`)

See [`firestore.rules`](firestore.rules) for production Firestore Security Rules enforcing read-only access for members and full write permissions for the administrator.

---

## Getting Started

### Prerequisites
- Flutter SDK installed (`flutter doctor`)
- Android Studio / VS Code with Android SDK or physical device
- A Firebase project with **Email/Password Authentication** and **Cloud Firestore** enabled

### Installation & Run

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Verify code analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```

3. **Run on connected Android device or emulator**:
   ```bash
   flutter run
   ```

4. **Build release APK**:
   ```bash
   flutter build apk --release
   ```

---

## Security & Production Checklist

- Deploy [`firestore.rules`](firestore.rules) to your Firebase project so role permissions are enforced on the server, not only in the UI.
- Before publishing to Google Play, configure a release `keystore` and `android/key.properties` instead of debug signing in `android/app/build.gradle.kts`.
- If this repository is **public**, review whether `android/app/google-services.json` and `lib/firebase_options.dart` should be excluded or restricted via Firebase App Check / API key restrictions in Google Cloud Console.
