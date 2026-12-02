import 'package:intl/intl.dart';
import 'package:ledger_client/ledger_client.dart';

abstract final class LedgerCalendar {
  /// Keeps the date picker's calendar components. System instants use toUtc().
  static DateTime utcDay(DateTime selected) =>
      DateTime.utc(selected.year, selected.month, selected.day);

  static String formatDate(
    DateTime day, {
    required DateFormatType format,
    required String locale,
  }) => DateFormat(switch (format) {
    DateFormatType.dayMonthYear => 'dd MMM yyyy',
    DateFormatType.monthDayYear => 'MMM dd, yyyy',
    DateFormatType.yearMonthDay => 'yyyy-MM-dd',
  }, locale).format(day);

  static bool sameMonth(MonthPeriod a, MonthPeriod b) =>
      a.year == b.year && a.month == b.month;

  static MonthPeriod monthOf(DateTime selected) {
    RangeError.checkValueInInterval(selected.year, 1, 9999, 'year');
    return MonthPeriod(month: selected.month, year: selected.year);
  }

  static MonthPeriod shiftMonth(MonthPeriod period, int months) {
    RangeError.checkValueInInterval(period.year, 1, 9999, 'year');
    RangeError.checkValueInInterval(period.month, 1, 12, 'month');
    final index = (period.year - 1) * 12 + period.month - 1;
    final shifted =
        index +
        RangeError.checkValueInInterval(
          months,
          -index,
          9999 * 12 - 1 - index,
          'months',
        );
    return MonthPeriod(month: shifted % 12 + 1, year: shifted ~/ 12 + 1);
  }
}
