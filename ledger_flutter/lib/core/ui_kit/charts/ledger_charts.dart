import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_color_scheme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class LedgerChartSeries {
  const LedgerChartSeries({
    required this.label,
    required this.amounts,
    this.color,
  });

  final String label;
  final List<int> amounts;
  final Color? color;
}

@immutable
class LedgerChartLegendItem {
  const LedgerChartLegendItem({
    required this.label,
    required this.color,
    this.value,
  });

  final String label;
  final Color color;
  final String? value;
}

class LedgerChartLegend extends StatelessWidget {
  const LedgerChartLegend({
    required this.items,
    this.vertical = false,
    super.key,
  });

  final List<LedgerChartLegendItem> items;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final style = theme.typography.captionRegular.copyWith(
      color: theme.colors.textSecondary,
    );
    final children = [
      for (final item in items)
        Row(
          mainAxisSize: vertical ? MainAxisSize.max : MainAxisSize.min,
          spacing: theme.spacing.xSmall,
          children: [
            Container(
              width: theme.spacing.xSmall,
              height: theme.spacing.xSmall,
              decoration: BoxDecoration(
                color: item.color,
                shape: BoxShape.circle,
              ),
            ),
            if (vertical)
              Expanded(child: Text(item.label, style: style))
            else
              Flexible(child: Text(item.label, style: style)),
            if (item.value case final value?)
              Flexible(
                child: Text(value, textAlign: TextAlign.end, style: style),
              ),
          ],
        ),
    ];
    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.small,
        children: children,
      );
    }
    return Wrap(
      spacing: theme.spacing.medium,
      runSpacing: theme.spacing.xSmall,
      children: children,
    );
  }
}

class LedgerBarChart extends StatelessWidget {
  const LedgerBarChart({
    required this.labels,
    required this.series,
    required this.currency,
    this.locale = 'en',
    this.showLegend = true,
    this.emptyLabel,
    this.semanticsLabel,
    super.key,
  });

  final List<String> labels;
  final List<LedgerChartSeries> series;
  final String currency;
  final String locale;
  final bool showLegend;
  final String? emptyLabel;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => _CartesianPlot(
    labels: labels,
    series: series,
    currency: currency,
    locale: locale,
    showLegend: showLegend,
    emptyLabel: emptyLabel ?? context.l10n.noChartData,
    semanticsLabel: semanticsLabel,
    builder: (context, plot) {
      final theme = context.ledgerTheme;
      final barGap = math.min(
        theme.spacing.xXSmall,
        plot.slotWidth / (series.length * 4),
      );
      final width = math.min(
        theme.layout.chartGroupedBarWidth,
        plot.slotWidth * 0.68 / series.length,
      );
      return BarChart(
        BarChartData(
          minY: plot.minY,
          maxY: plot.maxY,
          alignment: BarChartAlignment.spaceAround,
          titlesData: plot.titles,
          gridData: plot.grid,
          borderData: plot.border,
          barGroups: [
            for (final (index, _) in labels.indexed)
              BarChartGroupData(
                x: index,
                barsSpace: barGap,
                barRods: [
                  for (final (seriesIndex, item) in series.indexed)
                    BarChartRodData(
                      toY: item.amounts[index].toDouble(),
                      width: width,
                      color: plot.colors[seriesIndex],
                      borderRadius: BorderRadius.circular(theme.radius.small),
                    ),
                ],
              ),
          ],
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              tooltipBorderRadius: BorderRadius.circular(theme.radius.medium),
              tooltipPadding: EdgeInsets.all(theme.spacing.small),
              tooltipBorder: BorderSide(
                color: theme.colors.border,
                width: theme.layout.borderWidth,
              ),
              getTooltipColor: (_) => theme.colors.surface,
              maxContentWidth: theme.layout.menuItemWidth,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItem: (group, _, _, seriesIndex) {
                final item = series[seriesIndex];
                final amount = LedgerMoney.format(
                  item.amounts[group.x],
                  currency: currency,
                  locale: locale,
                );
                return BarTooltipItem(
                  '${labels[group.x]}\n${item.label}  $amount',
                  theme.typography.captionRegular.copyWith(
                    color: theme.colors.textPrimary,
                  ),
                );
              },
            ),
          ),
        ),
        duration: ledgerAnimationDuration(context),
        curve: theme.motion.themeCurve,
      );
    },
  );
}

class LedgerLineChart extends StatelessWidget {
  const LedgerLineChart({
    required this.labels,
    required this.series,
    required this.currency,
    this.locale = 'en',
    this.showLegend = true,
    this.showPoints = true,
    this.compactAxis = false,
    this.emptyLabel,
    this.semanticsLabel,
    super.key,
  });

  final List<String> labels;
  final List<LedgerChartSeries> series;
  final String currency;
  final String locale;
  final bool showLegend;
  final bool showPoints;
  final bool compactAxis;
  final String? emptyLabel;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => _CartesianPlot(
    labels: labels,
    series: series,
    currency: currency,
    locale: locale,
    showLegend: showLegend,
    emptyLabel: emptyLabel ?? context.l10n.noChartData,
    semanticsLabel: semanticsLabel,
    compactAxis: compactAxis,
    builder: (context, plot) {
      final theme = context.ledgerTheme;
      return LineChart(
        LineChartData(
          minX: -0.5,
          maxX: labels.length - 0.5,
          minY: plot.minY,
          maxY: plot.maxY,
          titlesData: plot.titles,
          gridData: plot.grid,
          borderData: plot.border,
          lineBarsData: [
            for (final (index, item) in series.indexed)
              LineChartBarData(
                spots: [
                  for (final (x, amount) in item.amounts.indexed)
                    FlSpot(x.toDouble(), amount.toDouble()),
                ],
                barWidth: theme.layout.selectedBorderWidth,
                isStrokeCapRound: true,
                color: plot.colors[index],
                dotData: FlDotData(
                  show: showPoints,
                  getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                    radius: 3,
                    color: plot.colors[index],
                    strokeWidth: 0,
                  ),
                ),
              ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipBorderRadius: BorderRadius.circular(theme.radius.medium),
              tooltipPadding: EdgeInsets.all(theme.spacing.small),
              tooltipBorder: BorderSide(
                color: theme.colors.border,
                width: theme.layout.borderWidth,
              ),
              getTooltipColor: (_) => theme.colors.surface,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              maxContentWidth: theme.layout.menuItemWidth,
              getTooltipItems: (spots) => [
                for (final (index, spot) in spots.indexed)
                  LineTooltipItem(
                    _lineTooltip(
                      spot,
                      index: index,
                    ),
                    theme.typography.captionRegular.copyWith(
                      color: theme.colors.textPrimary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        duration: ledgerAnimationDuration(context),
        curve: theme.motion.themeCurve,
      );
    },
  );

  String _lineTooltip(LineBarSpot spot, {required int index}) {
    final item = series[spot.barIndex];
    final amount = LedgerMoney.format(
      item.amounts[spot.spotIndex],
      currency: currency,
      locale: locale,
    );
    final title = index == 0 ? '${labels[spot.spotIndex]}\n' : '';
    return '$title${item.label}  $amount';
  }
}

class _CartesianPlot extends StatelessWidget {
  const _CartesianPlot({
    required this.labels,
    required this.series,
    required this.currency,
    required this.locale,
    required this.showLegend,
    required this.emptyLabel,
    required this.semanticsLabel,
    required this.builder,
    this.compactAxis = false,
  });

  final List<String> labels;
  final List<LedgerChartSeries> series;
  final String currency;
  final String locale;
  final bool showLegend;
  final String emptyLabel;
  final String? semanticsLabel;
  final Widget Function(BuildContext, _PlotAppearance) builder;
  final bool compactAxis;

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty ||
        series.isEmpty ||
        series.every((item) => item.amounts.isEmpty)) {
      return _EmptyChart(label: emptyLabel);
    }
    if (series.any((item) => item.amounts.length != labels.length)) {
      throw ArgumentError(
        'Every chart series needs one amount for each label.',
      );
    }
    final theme = context.ledgerTheme;
    final colors = [
      for (final (index, item) in series.indexed)
        item.color ?? _seriesColor(theme.colors, index),
    ];
    var min = 0.0;
    var max = 0.0;
    for (final item in series) {
      for (final amount in item.amounts) {
        final coordinate = amount.toDouble();
        min = math.min(min, coordinate);
        max = math.max(max, coordinate);
      }
    }
    final interval = _tickInterval((max - min) / 4);
    final axis = NumberFormat.compactSimpleCurrency(
      locale: locale,
      name: currency,
      decimalDigits: interval < 100 ? 2 : 0,
    );
    final minY = (min / interval).floorToDouble() * interval;
    final maxY = max == min
        ? interval * 4
        : (max / interval).ceilToDouble() * interval;
    final axisStyle = theme.typography.captionRegular.copyWith(
      color: theme.colors.textMuted,
    );
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final labelWidth = [minY, minY + interval, maxY - interval, maxY]
        .map(
          (tick) => TextPainter.computeWidth(
            text: TextSpan(text: axis.format(tick / 100), style: axisStyle),
            textDirection: textDirection,
            textScaler: textScaler,
          ),
        )
        .fold<double>(0, math.max);
    return LayoutBuilder(
      builder: (context, constraints) {
        final minimumAxisWidth =
            !compactAxis &&
                constraints.maxWidth >= theme.layout.chartMobileWidth
            ? 64.0
            : 42.0;
        final axisWidth = math.max(
          minimumAxisWidth,
          labelWidth + theme.spacing.xXSmall,
        );
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : theme.layout.chartDesktopWidth;
        if (width <= axisWidth + theme.spacing.xLarge) {
          return _EmptyChart(label: emptyLabel);
        }
        final slotWidth = (width - axisWidth) / labels.length;
        final labelStride = math.max(1, (36 / slotWidth).ceil());
        return Semantics(
          container: true,
          image: true,
          excludeSemantics: true,
          label: [
            ?semanticsLabel,
            for (final (index, label) in labels.indexed)
              [
                label,
                for (final item in series)
                  '${item.label} ${LedgerMoney.format(item.amounts[index], currency: currency, locale: locale)}',
              ].join(', '),
          ].join('. '),
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: theme.spacing.small,
              children: [
                SizedBox(
                  height: theme.layout.chartPlotHeight,
                  child: builder(context, (
                    minY: minY,
                    maxY: maxY,
                    colors: colors,
                    slotWidth: slotWidth,
                    border: FlBorderData(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: theme.colors.divider,
                          width: theme.layout.borderWidth,
                        ),
                      ),
                    ),
                    grid: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: interval,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: theme.colors.divider,
                        strokeWidth: theme.layout.borderWidth,
                      ),
                    ),
                    titles: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: interval,
                          reservedSize: axisWidth,
                          getTitlesWidget: (value, meta) => Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              axis.format(value / 100),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: axisStyle,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          reservedSize: theme.spacing.xXLarge,
                          getTitlesWidget: (value, meta) {
                            final index = value.round();
                            if (value != index ||
                                index < 0 ||
                                index >= labels.length ||
                                index % labelStride != 0) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              space: theme.spacing.xSmall,
                              child: SizedBox(
                                width: slotWidth * labelStride,
                                child: Text(
                                  labels[index],
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  style: axisStyle.copyWith(
                                    color: theme.colors.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  )),
                ),
                if (showLegend)
                  LedgerChartLegend(
                    items: [
                      for (final (index, item) in series.indexed)
                        LedgerChartLegendItem(
                          label: item.label,
                          color: colors[index],
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

typedef _PlotAppearance = ({
  double minY,
  double maxY,
  List<Color> colors,
  double slotWidth,
  FlTitlesData titles,
  FlGridData grid,
  FlBorderData border,
});

double _tickInterval(double estimate) {
  if (estimate <= 0) return 100;
  final order = math.pow(
    10,
    math.max(0, (math.log(estimate) / math.ln10).floor()),
  );
  final factor = estimate / order;
  return order *
      (factor <= 1
          ? 1.0
          : factor <= 2
          ? 2.0
          : factor <= 5
          ? 5.0
          : 10.0);
}

@immutable
class LedgerDonutSlice {
  const LedgerDonutSlice({
    required this.label,
    required this.amount,
    this.color,
    this.shareLabel,
  });

  final String label;
  final int amount;
  final Color? color;
  final String? shareLabel;
}

class LedgerDonutChart extends StatelessWidget {
  const LedgerDonutChart({
    required this.slices,
    required this.total,
    required this.currency,
    this.locale = 'en',
    this.totalLabel,
    this.showLegend = true,
    this.emptyLabel,
    super.key,
  });

  final List<LedgerDonutSlice> slices;
  final int total;
  final String currency;
  final String locale;
  final String? totalLabel;
  final bool showLegend;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (slices.any((slice) => slice.amount < 0)) {
      throw ArgumentError('Donut chart amounts must be non-negative.');
    }
    if (slices.isEmpty) {
      return _EmptyChart(label: emptyLabel ?? context.l10n.noChartData);
    }
    final theme = context.ledgerTheme;
    final colors = [
      for (final (index, slice) in slices.indexed)
        slice.color ?? _seriesColor(theme.colors, index),
    ];
    final hasPositiveValues = slices.any((slice) => slice.amount > 0);
    final legend = LedgerChartLegend(
      vertical: true,
      items: [
        for (final (index, slice) in slices.indexed)
          LedgerChartLegendItem(
            label: slice.label,
            color: colors[index],
            value: [
              LedgerMoney.format(
                slice.amount,
                currency: currency,
                locale: locale,
              ),
              ?slice.shareLabel,
            ].join(' · '),
          ),
      ],
    );
    final formattedTotal = LedgerMoney.format(
      total,
      currency: currency,
      locale: locale,
    );
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label: [
        [totalLabel, formattedTotal].nonNulls.join(' '),
        for (final item in legend.items) '${item.label}, ${item.value}',
      ].join('. '),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : theme.layout.chartDesktopWidth;
          final diameter = math.min(width, theme.layout.chartDonutDiameter);
          final ring =
              theme.layout.chartDonutRingWidth *
              diameter /
              theme.layout.chartDonutDiameter;
          final radius = diameter / 2 - ring;
          final chart = SizedBox.square(
            dimension: diameter,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!hasPositiveValues && ring > 0)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colors.surfaceTertiary,
                        width: ring,
                      ),
                    ),
                    child: SizedBox.square(dimension: diameter),
                  )
                else if (ring > 0)
                  PieChart(
                    PieChartData(
                      startDegreeOffset: -90,
                      sectionsSpace: theme.layout.selectedBorderWidth,
                      centerSpaceRadius: radius,
                      pieTouchData: PieTouchData(enabled: false),
                      sections: [
                        for (final (index, slice) in slices.indexed)
                          if (slice.amount > 0)
                            PieChartSectionData(
                              value: slice.amount.toDouble(),
                              radius: ring,
                              color: colors[index],
                              showTitle: false,
                            ),
                      ],
                    ),
                    duration: ledgerAnimationDuration(context),
                    curve: theme.motion.themeCurve,
                  ),
                SizedBox(
                  width: radius * 1.8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: theme.spacing.xXSmall,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formattedTotal,
                          style: theme.typography.headingH4.copyWith(
                            color: theme.colors.textPrimary,
                          ),
                        ),
                      ),
                      if (totalLabel case final text?)
                        Text(
                          text,
                          style: theme.typography.captionRegular.copyWith(
                            color: theme.colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
          if (!showLegend) return Center(heightFactor: 1, child: chart);
          if (width >= 480) {
            return SizedBox(
              width: width,
              child: Row(
                spacing: theme.spacing.xLarge,
                children: [
                  chart,
                  Expanded(child: legend),
                ],
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.xLarge,
            children: [chart, legend],
          );
        },
      ),
    );
  }
}

class LedgerChartPanel extends StatelessWidget {
  const LedgerChartPanel({
    required this.title,
    required this.chart,
    this.subtitle,
    this.action,
    this.compact = false,
    super.key,
  });

  final String title;
  final Widget chart;
  final String? subtitle;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return LedgerSurface(
      padding: EdgeInsets.all(
        compact ? theme.spacing.medium : theme.spacing.xLarge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: compact ? theme.spacing.small : theme.spacing.medium,
        children: [
          Row(
            spacing: theme.spacing.small,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: theme.spacing.xXSmall,
                  children: [
                    Semantics(
                      container: true,
                      headingLevel: 2,
                      child: Text(
                        title,
                        style:
                            (compact
                                    ? theme.typography.headingH6
                                    : theme.typography.headingH4)
                                .copyWith(
                                  color: theme.colors.textPrimary,
                                ),
                      ),
                    ),
                    if (subtitle case final text?)
                      Text(
                        text,
                        style: theme.typography.captionRegular.copyWith(
                          color: theme.colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (action case final item?) Flexible(child: item),
            ],
          ),
          chart,
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return SizedBox(
      height: theme.layout.chartPlotHeight,
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.typography.bodySmall.copyWith(
            color: theme.colors.textMuted,
          ),
        ),
      ),
    );
  }
}

Color _seriesColor(LedgerColorScheme colors, int index) => [
  colors.chartPrimary,
  colors.chartSecondary,
  colors.chartTertiary,
  colors.chartAccent1,
  colors.chartAccent2,
  colors.chartAccent3,
  colors.chartAccent4,
  colors.chartAccent5,
][index % 8];
