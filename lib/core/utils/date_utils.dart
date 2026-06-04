import 'package:intl/intl.dart';

class DateUtils {
  DateUtils._();

  static String formatDisplay(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatApi(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  static String formatDDMMYYYY(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  
  static DateTime? tryParse(String value) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }
}
