import 'package:intl/intl.dart';

class Formatters {
  static String currency(dynamic amount) {
    if (amount == null) return 'Rs. 0';
    final value = amount is String ? double.tryParse(amount) ?? 0 : (amount as num).toDouble();
    final formatter = NumberFormat('#,##0', 'en_US');
    return 'Rs. ${formatter.format(value)}';
  }

  static String number(dynamic value) {
    if (value == null) return '0';
    final n = value is String ? double.tryParse(value) ?? 0 : (value as num).toDouble();
    return NumberFormat('#,##0.##', 'en_US').format(n);
  }

  static String date(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String dateShort(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String today() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  static String currentMonth() => DateFormat('yyyy-MM').format(DateTime.now());

  static String monthStart() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month, 1));
  }

  static String monthYear(String? monthStr) {
    if (monthStr == null) return '-';
    try {
      final date = DateTime.parse('$monthStr-01');
      return DateFormat('MMMM yyyy').format(date);
    } catch (e) {
      return monthStr;
    }
  }

  static String dayMonth(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String percentage(dynamic value) {
    if (value == null) return '0%';
    final n = value is String ? double.tryParse(value) ?? 0 : (value as num).toDouble();
    return '${n.toStringAsFixed(1)}%';
  }
}
