import 'package:intl/intl.dart';

class CurrencyFormatter {
  // Formats amounts using standard Indian numbering system (e.g. ₹60, ₹1,250, ₹12,500, ₹1,25,000)
  static final NumberFormat _inrFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimalFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String format(num amount) {
    if (amount % 1 == 0) {
      return _inrFormatter.format(amount);
    } else {
      return _inrDecimalFormatter.format(amount);
    }
  }

  static String formatWithoutSymbol(num amount) {
    if (amount % 1 == 0) {
      return NumberFormat.decimalPattern('en_IN').format(amount);
    } else {
      return NumberFormat('#,##,##0.00', 'en_IN').format(amount);
    }
  }
}

class AppDateFormatter {
  // Example: 05 October 2026
  static String formatFull(DateTime date) {
    return DateFormat('dd MMMM yyyy').format(date);
  }

  // Example: 05 Oct 2026
  static String formatShort(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  // Example: 05 OCT 2026
  static String formatDateGroup(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date).toUpperCase();
  }

  // Example: Monday, 05 October 2026
  static String formatWithDay(DateTime date) {
    return DateFormat('EEEE, dd MMMM yyyy').format(date);
  }

  // Example: 08:30 PM
  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  // Example: October 2026
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  // Relative or readable: "Today", "Yesterday", or "05 Oct 2026"
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(date.year, date.month, date.day);
    final diff = today.difference(itemDate).inDays;

    if (diff == 0) {
      return 'Today';
    } else if (diff == 1) {
      return 'Yesterday';
    } else {
      return formatShort(date);
    }
  }
}
