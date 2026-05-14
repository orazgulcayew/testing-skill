import 'package:intl/intl.dart';

class AppDateFormatting {
  static String formatDateFull(DateTime date, {String? locale}) {
    return DateFormat('EEE dd MMM yyyy HH:mm', locale).format(date);
  }

  static String formatHour(DateTime date, {String? locale}) {
    return DateFormat('HH:mm', locale).format(date);
  }

  static String formatDateShort(DateTime date, {String? locale}) {
    return DateFormat('dd/MM', locale).format(date);
  }

  static String formatDateMedium(DateTime date, {String? locale}) {
    return DateFormat('dd/MM/yyyy', locale).format(date);
  }

  static String formatDateDayMonthYear(DateTime date, {String? locale}) {
    return DateFormat('MMM dd, yyyy', locale).format(date);
  }

  static String formatDateMonthHourMinute(DateTime date, {String? locale}) {
    return DateFormat('MMM d, HH:mm', locale).format(date);
  }

  static String formatDateExport(DateTime date) {
    return DateFormat('yyyy-MM-dd_HH-mm-ss').format(date);
  }

  static String formatDateMonthHourMinuteYear(DateTime date, {String? locale}) {
    return DateFormat('MMM d, yyyy HH:mm', locale).format(date);
  }
}
