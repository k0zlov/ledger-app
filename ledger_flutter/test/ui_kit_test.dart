import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/ledger_ui_kit.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'buttons render their styles and sizes and block disabled actions',
    (tester) async {
      var presses = 0;
      void press() => presses++;

      await tester.pumpWidget(
        _app(
          Column(
            children: [
              LedgerButton(
                label: 'Primary',
                onPressed: press,
                size: LedgerButtonSize.small,
              ),
              LedgerButton(
                label: 'Secondary',
                onPressed: press,
                variant: LedgerButtonVariant.secondary,
              ),
              LedgerButton(
                label: 'Tertiary',
                onPressed: press,
                variant: LedgerButtonVariant.tertiary,
                size: LedgerButtonSize.large,
              ),
              const LedgerButton(label: 'Disabled', onPressed: null),
              LedgerButton(label: 'Saving', onPressed: press, loading: true),
              LedgerIconButton(
                icon: LedgerIcons.search,
                tooltip: 'Search',
                onPressed: press,
              ),
            ],
          ),
        ),
      );

      final theme = LedgerTheme.light;
      final primary = find.widgetWithText(TextButton, 'Primary');
      final secondary = find.widgetWithText(TextButton, 'Secondary');
      final tertiary = find.widgetWithText(TextButton, 'Tertiary');
      expect(_background(tester, primary), theme.colors.primary);
      expect(_background(tester, secondary), theme.colors.surface);
      expect(_background(tester, tertiary), Colors.transparent);
      expect(tester.getSize(primary).height, theme.layout.buttonSmallHeight);
      expect(tester.getSize(secondary).height, theme.layout.buttonMediumHeight);
      expect(tester.getSize(tertiary).height, theme.layout.buttonLargeHeight);

      await tester.tap(primary);
      expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, 'Search');
      await tester.tap(find.byType(LedgerIconButton));
      await tester.tap(find.text('Disabled'));
      await tester.tap(find.text('Saving'));
      expect(presses, 2);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    },
  );

  testWidgets('focused Ledger button can be activated by keyboard', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var pressed = false;
    await tester.pumpWidget(
      _app(
        LedgerButton(
          label: 'Save',
          focusNode: focus,
          onPressed: () => pressed = true,
        ),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, isTrue);
  });

  testWidgets('input helper, focus and error styling use Ledger tokens', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);

    Widget field({String? error}) => LedgerTextField(
      label: 'Name',
      placeholder: 'Enter name',
      helperText: 'Shown on this account',
      errorText: error,
      controller: controller,
      focusNode: focus,
    );

    final box = find.descendant(
      of: find.byType(LedgerTextField),
      matching: find.byType(AnimatedContainer),
    );
    Color borderColor() {
      final decoration =
          tester.widget<AnimatedContainer>(box).foregroundDecoration!
              as BoxDecoration;
      return (decoration.border! as Border).top.color;
    }

    await tester.pumpWidget(_app(field()));
    expect(find.text('Shown on this account'), findsOneWidget);
    expect(borderColor(), LedgerTheme.light.colors.inputBorder);

    await tester.enterText(find.byType(TextField), 'Bank');
    await tester.pumpAndSettle();
    expect(controller.text, 'Bank');
    expect(borderColor(), LedgerTheme.light.colors.inputBorderFocus);

    await tester.pumpWidget(_app(field(error: 'Name already exists')));
    await tester.pumpAndSettle();
    expect(find.text('Name already exists'), findsOneWidget);
    expect(find.text('Shown on this account'), findsNothing);
    expect(borderColor(), LedgerTheme.light.colors.inputErrorBorder);

    await tester.pumpWidget(_app(const SizedBox.shrink()));
    controller.text = 'Still owned by the caller';
    expect(controller.text, 'Still owned by the caller');
  });

  testWidgets(
    'amount uses locale-aware integer parsing and reports invalid input',
    (tester) async {
      final amounts = <int?>[];
      await tester.pumpWidget(
        _app(
          LedgerAmountField(
            label: 'Amount',
            locale: 'de_DE',
            currencyLabel: 'EUR',
            onAmountChanged: amounts.add,
          ),
        ),
      );
      final field = find.byType(TextField);
      await tester.enterText(field, '1.234,56');
      await tester.enterText(field, '-0,01');
      await tester.enterText(field, '0,009');
      expect(amounts, [123456, -1, null]);
      expect(find.text('EUR'), findsOneWidget);
    },
  );

  testWidgets('select returns a typed value and Escape closes the overlay', (
    tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => LedgerSelect<int>(
            label: 'Account',
            placeholder: 'Choose account',
            options: const [
              LedgerSelectOption(value: 10, label: 'Cash'),
              LedgerSelectOption(value: 20, label: 'Savings'),
              LedgerSelectOption(value: 30, label: 'Archived', enabled: false),
            ],
            value: selected,
            onChanged: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Choose account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archived'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    await tester.tap(find.text('Savings'));
    await tester.pumpAndSettle();
    expect(selected, 20);
    expect(find.text('Savings'), findsOneWidget);

    await tester.tap(find.text('Savings'));
    await tester.pumpAndSettle();
    expect(find.text('Cash'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Cash'), findsNothing);
  });

  testWidgets('date field returns the selected day at UTC midnight', (
    tester,
  ) async {
    DateTime? picked;
    await tester.pumpWidget(
      _app(
        LedgerDateField(
          label: 'Date',
          value: DateTime(2026, 11, 5, 18),
          firstDate: DateTime(2026, 11),
          lastDate: DateTime(2026, 11, 30),
          formatDate: (value) => value.toIso8601String(),
          onChanged: (value) => picked = value,
        ),
      ),
    );

    await tester.tap(find.text('2026-11-05T00:00:00.000Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, DateTime.utc(2026, 11, 12));
    expect(picked?.isUtc, isTrue);
  });

  testWidgets('switch, checkbox and chip report changes through callbacks', (
    tester,
  ) async {
    var alerts = false;
    bool? budget = true;
    var pinned = false;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              LedgerSwitch(
                value: alerts,
                label: 'Enable alerts',
                onChanged: (value) => setState(() => alerts = value),
              ),
              LedgerCheckbox(
                value: budget,
                label: 'Include in budget',
                tristate: true,
                onChanged: (value) => setState(() => budget = value),
              ),
              const LedgerSwitch(
                value: false,
                label: 'Unavailable',
                onChanged: null,
              ),
              LedgerChip(
                label: 'Pinned',
                selected: pinned,
                onChanged: (value) => setState(() => pinned = value),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Enable alerts'));
    await tester.tap(find.text('Include in budget'));
    await tester.tap(find.text('Unavailable'));
    await tester.tap(find.text('Pinned'));
    await tester.pumpAndSettle();
    expect(alerts, isTrue);
    expect(budget, isNull);
    expect(pinned, isTrue);

    await tester.tap(find.text('Include in budget'));
    await tester.pumpAndSettle();
    expect(budget, isFalse);
  });

  testWidgets('segmented and tab selectors return the active value', (
    tester,
  ) async {
    var segment = 0;
    var tab = 0;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              LedgerSegmentedControl(
                choices: const [
                  (value: 0, label: 'Expense'),
                  (value: 1, label: 'Income'),
                  (value: 2, label: 'Transfer'),
                ],
                value: segment,
                disabledValues: const {2},
                onChanged: (value) => setState(() => segment = value),
              ),
              LedgerTabSelector(
                tabs: const [
                  (value: 0, label: 'Overview'),
                  (value: 1, label: 'Cash flow'),
                ],
                value: tab,
                onChanged: (value) => setState(() => tab = value),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Transfer'));
    expect(segment, 0);
    await tester.tap(find.text('Income'));
    await tester.tap(find.text('Cash flow'));
    await tester.pumpAndSettle();
    expect(segment, 1);
    expect(tab, 1);
  });

  testWidgets('budget retains over-limit percentage and negative remainder', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LedgerBudgetCard(
          category: 'Groceries',
          spent: 12520,
          limit: 10000,
          remaining: -2520,
          percentUsed: 125.2,
          currency: 'USD',
          status: LedgerBudgetStatus.exceeded,
        ),
      ),
    );

    expect(find.text('125.2%'), findsOneWidget);
    expect(find.text(r'-$25.20'), findsOneWidget);
    expect(find.text('Exceeded'), findsOneWidget);
    final fill = find.descendant(
      of: find.byType(LedgerProgressIndicator),
      matching: find.byType(FractionallySizedBox),
    );
    expect(tester.widget<FractionallySizedBox>(fill).widthFactor, 1);
    expect(
      tester.getSize(fill).height,
      LedgerTheme.light.layout.progressTrackHeight,
    );
  });

  testWidgets('empty charts render a message and zero series still render', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            LedgerBarChart(labels: [], series: [], currency: 'USD'),
            LedgerLineChart(labels: [], series: [], currency: 'USD'),
            LedgerDonutChart(slices: [], total: 0, currency: 'USD'),
          ],
        ),
        scroll: true,
      ),
    );
    expect(find.text('No chart data'), findsNWidgets(3));
    expect(find.byType(BarChart), findsNothing);
    expect(find.byType(LineChart), findsNothing);
    expect(find.byType(PieChart), findsNothing);

    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            LedgerBarChart(
              labels: ['May'],
              series: [
                LedgerChartSeries(label: 'Saved', amounts: [0]),
              ],
              currency: 'USD',
            ),
            LedgerDonutChart(
              slices: [LedgerDonutSlice(label: 'House', amount: 0)],
              total: 0,
              currency: 'USD',
            ),
          ],
        ),
      ),
    );
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('No chart data'), findsNothing);
    expect(find.text('House'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI Kit resolves colors from the active theme', (tester) async {
    const button = LedgerButton(label: 'Save', onPressed: _noop);
    final finder = find.widgetWithText(TextButton, 'Save');
    await tester.pumpWidget(_app(button));
    expect(_background(tester, finder), LedgerTheme.light.colors.primary);
    await tester.pumpWidget(_app(button, mode: ThemeMode.dark));
    await tester.pumpAndSettle();
    expect(_background(tester, finder), LedgerTheme.dark.colors.primary);
  });

  testWidgets('dialog actions return a result and cancellation dismisses', (
    tester,
  ) async {
    bool? accepted;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => LedgerButton(
            label: 'Open dialog',
            onPressed: () async {
              accepted = await LedgerDialog.show<bool>(
                context,
                builder: (context) => LedgerDialog(
                  title: 'Confirm change',
                  description: 'Review before continuing.',
                  primaryLabel: 'Confirm',
                  secondaryLabel: 'Cancel',
                  onPrimaryPressed: () => Navigator.of(context).pop(true),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(accepted, isTrue);
    expect(find.byType(LedgerDialog), findsNothing);

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(accepted, isNull);
    expect(find.byType(LedgerDialog), findsNothing);
  });

  testWidgets(
    'financial rows, charts and fields fit narrow text-scaled layouts',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      const body = Column(
        children: [
          LedgerPageHeader(
            title: 'Long financial overview',
            action: LedgerIconButton(
              icon: LedgerIcons.more,
              tooltip: 'Actions',
              onPressed: _noop,
            ),
          ),
          LedgerTransactionRow(
            title: 'A long merchant description',
            type: TransactionType.expense,
            amount: 12345678901,
            currency: 'EUR',
            locale: 'de_DE',
            category: 'Groceries and household items',
            dateLabel: '29 Nov',
            account: 'Joint household account',
          ),
          LedgerCategoryRow(
            label: 'Groceries and household items',
            amount: 960000000,
            currency: 'UAH',
            shareLabel: '22.9%',
          ),
          LedgerAccountCard(
            name: 'Shared household savings',
            balance: -5000000,
            currency: 'EUR',
          ),
          LedgerTextArea(
            label: 'Description',
            placeholder: 'Add more details about this transaction',
          ),
          LedgerChartPanel(
            title: 'Income and expenses',
            chart: LedgerLineChart(
              labels: ['January with a long caption', 'February'],
              series: [
                LedgerChartSeries(label: 'Net total', amounts: [0, -13000]),
              ],
              currency: 'EUR',
            ),
          ),
          LedgerDonutChart(
            slices: [
              LedgerDonutSlice(
                label: 'Groceries and household items',
                amount: 12345678,
              ),
            ],
            total: 12345678,
            totalLabel: 'October expenses',
            currency: 'UAH',
          ),
        ],
      );
      for (final width in [320.0, 1024.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(_app(body, textScale: 1.8, scroll: true));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Width $width');
      }
    },
  );
}

Widget _app(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double textScale = 1,
  bool scroll = false,
}) => MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: mode,
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(textScale)),
    child: app!,
  ),
  home: Scaffold(body: scroll ? SingleChildScrollView(child: child) : child),
);

Color? _background(WidgetTester tester, Finder button) =>
    tester.widget<TextButton>(button).style?.backgroundColor?.resolve({});

void _noop() {}
