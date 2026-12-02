import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/core/formatting/currency_codes.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger_client/ledger_client.dart';

void main() {
  test('formats every supported currency with a fixed two-decimal scale', () {
    expect(ledgerCurrencyCodes, hasLength(115));
    for (final currency in ledgerCurrencyCodes) {
      expect(
        LedgerMoney.format(1, currency: currency, locale: 'en_US'),
        contains('0.01'),
      );
    }
    expect(
      LedgerMoney.format(1234, currency: 'jpy', locale: 'en_US'),
      contains('12.34'),
    );
    expect(
      LedgerMoney.format(-123456, currency: 'USD', locale: 'en_US'),
      r'-$1,234.56',
    );
    expect(
      LedgerMoney.format(123456, currency: 'UAH', locale: 'uk'),
      contains('1\u00a0234,56'),
    );
    expect(() => LedgerMoney.format(100, currency: 'ZZZ'), throwsArgumentError);
  });

  test(
    'parses localized amounts exactly and rejects ambiguous or overflowing input',
    () {
      expect(LedgerMoney.tryParse('1,234.56'), 123456);
      expect(LedgerMoney.tryParse('  -1 234,56  ', locale: 'uk'), -123456);
      expect(LedgerMoney.tryParse('+0.01'), 1);
      expect(LedgerMoney.tryParse('-.1'), -10);
      expect(LedgerMoney.tryParse('1,23,456.78', locale: 'hi_IN'), 12345678);
      expect(LedgerMoney.tryParse('92233720368547758.07'), 9223372036854775807);
      expect(
        LedgerMoney.tryParse('-92233720368547758.08'),
        -9223372036854775808,
      );
      expect(
        LedgerMoney.format(-9223372036854775808, currency: 'USD'),
        r'-$92,233,720,368,547,758.08',
      );
      for (final input in [
        '',
        '1.005',
        '1,23',
        '+-',
        '1,,000',
        '12e3',
        '92233720368547758.08',
      ]) {
        expect(LedgerMoney.tryParse(input), isNull, reason: input);
      }
    },
  );

  test('preserves selected calendar components at UTC midnight', () {
    final selected = DateTime(2026, 3, 29, 23, 59);
    expect(LedgerCalendar.utcDay(selected), DateTime.utc(2026, 3, 29));
    expect(
      LedgerCalendar.utcDay(DateTime.utc(2027, 1, 1, 23)),
      DateTime.utc(2027),
    );
    final month = LedgerCalendar.monthOf(selected);
    expect((month.year, month.month), (2026, 3));
  });

  test(
    'navigates reporting months across years and validates supported bounds',
    () {
      final december = MonthPeriod(month: 12, year: 2026);
      final january = LedgerCalendar.shiftMonth(december, 1);
      expect((january.year, january.month), (2027, 1));
      expect(
        LedgerCalendar.shiftMonth(january, -1).toJson(),
        december.toJson(),
      );
      expect(
        () => LedgerCalendar.shiftMonth(MonthPeriod(month: 1, year: 1), -1),
        throwsRangeError,
      );
      expect(
        () => LedgerCalendar.shiftMonth(MonthPeriod(month: 13, year: 2026), 0),
        throwsRangeError,
      );
    },
  );
}
