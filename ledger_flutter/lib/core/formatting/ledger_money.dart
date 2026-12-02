import 'package:intl/intl.dart';

import 'package:ledger/core/formatting/currency_codes.dart';

abstract final class LedgerMoney {
  static const fractionDigits = 2;
  static final _scale = BigInt.from(100);
  static final _digits = RegExp(r'^[0-9]+$');
  static final _groupingSpaces = RegExp('[ \u00a0\u202f]');

  static String format(
    int minorUnits, {
    required String currency,
    String locale = 'en',
  }) {
    return formatExact(
      BigInt.from(minorUnits),
      currency: currency,
      locale: locale,
    );
  }

  static String formatExact(
    BigInt minorUnits, {
    required String currency,
    String locale = 'en',
  }) {
    final code = currency.trim().toUpperCase();
    if (!ledgerCurrencyCodes.contains(code)) {
      throw ArgumentError.value(
        currency,
        'currency',
        'Unsupported currency code',
      );
    }
    final pattern = NumberFormat.simpleCurrency(
      locale: locale,
      name: code,
      decimalDigits: fractionDigits,
    );
    return _formatMinorUnits(minorUnits, pattern);
  }

  static String formatInput(int minorUnits, {String locale = 'en'}) =>
      _formatMinorUnits(
        BigInt.from(minorUnits),
        NumberFormat.decimalPattern(locale),
      );

  static String _formatMinorUnits(BigInt minorUnits, NumberFormat pattern) {
    final grouping = _grouping(pattern);
    final absolute = minorUnits.abs();
    final whole = _group(
      (absolute ~/ _scale).toString(),
      pattern.symbols.GROUP_SEP,
      grouping,
    );
    final fraction = (absolute % _scale).toString().padLeft(
      fractionDigits,
      '0',
    );
    final zero = pattern.symbols.ZERO_DIGIT.runes.single;
    final digits = _localizedDigits(
      '$whole${pattern.symbols.DECIMAL_SEP}$fraction',
      zero,
    );
    final negative = minorUnits.isNegative;
    final prefix = negative ? pattern.negativePrefix : pattern.positivePrefix;
    final suffix = negative ? pattern.negativeSuffix : pattern.positiveSuffix;
    return '$prefix$digits$suffix';
  }

  /// Parses a localized decimal input with at most two fractional digits.
  static int? tryParse(String input, {String locale = 'en'}) {
    final pattern = NumberFormat.decimalPattern(locale);
    final symbols = pattern.symbols;
    var text = input.trim();
    var negative = false;
    final negativePrefix = pattern.negativePrefix;
    final negativeSuffix = pattern.negativeSuffix;
    if (negativePrefix.isNotEmpty &&
        text.startsWith(negativePrefix) &&
        text.endsWith(negativeSuffix)) {
      negative = true;
      text = text.substring(
        negativePrefix.length,
        text.length - negativeSuffix.length,
      );
    } else if (text.startsWith('-')) {
      negative = true;
      text = text.substring(1);
    } else if (text.startsWith(symbols.PLUS_SIGN)) {
      text = text.substring(symbols.PLUS_SIGN.length);
    } else if (text.startsWith('+')) {
      text = text.substring(1);
    }
    if (text.isEmpty) return null;

    final separator = symbols.GROUP_SEP;
    if (separator.trim().isEmpty) {
      text = text.replaceAll(_groupingSpaces, separator);
    }
    final parts = _localizedDigits(
      text,
      symbols.ZERO_DIGIT.runes.single,
      toAscii: true,
    ).split(symbols.DECIMAL_SEP);
    if (parts.length > 2) return null;
    final fraction = parts.length == 2 ? parts.last : '';
    if (parts.length == 2 &&
        (fraction.length > fractionDigits || !_digits.hasMatch(fraction))) {
      return null;
    }

    final whole = parts.first.isEmpty ? '0' : parts.first;
    final digits = whole.replaceAll(separator, '');
    if (!_digits.hasMatch(digits)) return null;
    if (whole.contains(separator) &&
        _group(digits, separator, _grouping(pattern)) != whole) {
      return null;
    }

    final amount = BigInt.parse(
      '$digits${fraction.padRight(fractionDigits, '0')}',
    );
    final signed = negative ? -amount : amount;
    if (!signed.isValidInt) return null;
    final encoded = signed.toInt();
    return BigInt.from(encoded) == signed ? encoded : null;
  }

  static ({int first, int next}) _grouping(NumberFormat format) {
    // Use a small exact integer to read CLDR's primary and secondary group sizes.
    final pattern = NumberFormat.decimalPattern(format.locale);
    final groups = pattern
        .format(123456789012345)
        .split(pattern.symbols.GROUP_SEP);
    if (groups.length == 1) return (first: 0, next: 0);
    final first = groups.last.runes.length;
    return (
      first: first,
      next: groups.length > 2 ? groups[groups.length - 2].runes.length : first,
    );
  }

  static String _group(
    String digits,
    String separator,
    ({int first, int next}) sizes,
  ) {
    if (sizes.first == 0 || digits.length <= sizes.first) return digits;
    final groups = <String>[];
    var end = digits.length;
    var width = sizes.first;
    while (end > width) {
      groups.add(digits.substring(end - width, end));
      end -= width;
      width = sizes.next;
    }
    groups.add(digits.substring(0, end));
    return groups.reversed.join(separator);
  }

  static String _localizedDigits(
    String value,
    int zero, {
    bool toAscii = false,
  }) {
    const asciiZero = 0x30;
    final from = toAscii ? zero : asciiZero;
    final to = toAscii ? asciiZero : zero;
    if (from == to) return value;
    return String.fromCharCodes(
      value.runes.map(
        (rune) => rune >= from && rune <= from + 9 ? to + rune - from : rune,
      ),
    );
  }
}
