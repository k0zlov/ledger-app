/// UTC bounds for consecutive calendar months ending in the selected month.
(DateTime, DateTime) monthBounds(
  int month,
  int year, {
  required Never Function(String field, String message) invalid,
  int months = 1,
}) {
  if (month < 1 || month > 12) {
    invalid('month', 'Month must be between 1 and 12.');
  }
  if (year < 1 || year > 9999) {
    invalid('year', 'Year must be between 1 and 9999.');
  }
  final start = DateTime.utc(year, month - months + 1);
  if (start.year < 1) {
    invalid(
      'period',
      'The selected month must support the full reporting window.',
    );
  }
  return (start, DateTime.utc(year, month + 1));
}
