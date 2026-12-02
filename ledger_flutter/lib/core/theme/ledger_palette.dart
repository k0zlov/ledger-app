import 'package:flutter/painting.dart';

/// The Figma Palette collection. The source contains 74 color variables.
abstract final class LedgerPalette {
  // Primary
  static const primary50 = Color(0xFFF0FDFA);
  static const primary100 = Color(0xFFCCFBF1);
  static const primary200 = Color(0xFF99F6E4);
  static const primary300 = Color(0xFF5EEAD4);
  static const primary400 = Color(0xFF2DD4BF);
  static const primary500 = Color(0xFF14B8A6);
  static const primary600 = Color(0xFF0D9488);
  static const primary700 = Color(0xFF0F766E);
  static const primary800 = Color(0xFF115E59);
  static const primary900 = Color(0xFF134E4A);

  // Finance
  static const financeIncome = Color(0xFF16A34A);
  static const financeExpense = Color(0xFFDC2626);
  static const financeIncomeLight = Color(0xFFDCFCE7);
  static const financeExpenseLight = Color(0xFFFEE2E2);
  static const financeTransfer = Color(0xFF2563EB);
  static const financeTransferLight = Color(0xFFDBEAFE);

  // Chart
  static const Color chart1 = primary500;
  static const chart2 = Color(0xFF3B82F6);
  static const chart3 = Color(0xFF8B5CF6);
  static const chart4 = Color(0xFFF59E0B);
  static const chart5 = Color(0xFFEC4899);
  static const chart6 = Color(0xFF84CC16);
  static const chart7 = Color(0xFFF97316);
  static const chart8 = Color(0xFF06B6D4);

  // Neutral
  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral50 = Color(0xFFF9FAFB);
  static const neutral100 = Color(0xFFF3F4F6);
  static const neutral200 = Color(0xFFE5E7EB);
  static const neutral300 = Color(0xFFD1D5DB);
  static const neutral400 = Color(0xFF9CA3AF);
  static const neutral600 = Color(0xFF4B5563);
  static const neutral500 = Color(0xFF6B7280);
  static const neutral700 = Color(0xFF374151);
  static const neutral800 = Color(0xFF1F2937);
  static const neutral900 = Color(0xFF111827);
  static const neutral950 = Color(0xFF030712);

  // Secondary
  static const secondary50 = Color(0xFFEFF6FF);
  static const Color secondary100 = financeTransferLight;
  static const secondary200 = Color(0xFFBFDBFE);
  static const secondary300 = Color(0xFF93C5FD);
  static const secondary400 = Color(0xFF60A5FA);
  static const Color secondary500 = chart2;
  static const Color secondary600 = financeTransfer;
  static const secondary700 = Color(0xFF1D4ED8);
  static const secondary800 = Color(0xFF1E40AF);
  static const secondary900 = Color(0xFF1E3A8A);

  // Success
  static const success50 = Color(0xFFF0FDF4);
  static const Color success100 = financeIncomeLight;
  static const success200 = Color(0xFFBBF7D0);
  static const success500 = Color(0xFF22C55E);
  static const success700 = Color(0xFF15803D);
  static const success900 = Color(0xFF14532D);
  static const Color success600 = financeIncome;

  // Warning
  static const warning50 = Color(0xFFFFFBEB);
  static const warning100 = Color(0xFFFEF3C7);
  static const warning200 = Color(0xFFFDE68A);
  static const Color warning500 = chart4;
  static const warning600 = Color(0xFFD97706);
  static const warning700 = Color(0xFFB45309);
  static const warning900 = Color(0xFF78350F);

  // Error
  static const error50 = Color(0xFFFEF2F2);
  static const Color error100 = financeExpenseLight;
  static const error200 = Color(0xFFFECACA);
  static const error400 = Color(0xFFF87171);
  static const error500 = Color(0xFFEF4444);
  static const Color error600 = financeExpense;
  static const error700 = Color(0xFFB91C1C);
  static const error900 = Color(0xFF7F1D1D);

  // Info
  static const info50 = Color(0xFFECFEFF);
  static const info100 = Color(0xFFCFFAFE);
  static const info200 = Color(0xFFA5F3FC);
  static const Color info500 = chart8;
  static const info600 = Color(0xFF0891B2);
  static const info700 = Color(0xFF0E7490);
  static const info900 = Color(0xFF164E63);
}
