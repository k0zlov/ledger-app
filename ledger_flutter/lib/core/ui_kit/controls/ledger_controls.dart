import 'package:flutter/services.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:material_ui/material_ui.dart';

class LedgerCheckbox extends StatelessWidget {
  const LedgerCheckbox({
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.tristate = false,
    this.focusNode,
    super.key,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final String? semanticLabel;
  final bool tristate;
  final FocusNode? focusNode;

  bool? get _nextValue => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final selected = value != false;
    return Semantics(
      checked: value ?? false,
      mixed: value == null,
      enabled: onChanged != null,
      label: semanticLabel,
      child: LedgerInteractive(
        onPressed: onChanged == null ? null : () => onChanged!(_nextValue),
        focusNode: focusNode,
        builder: (context, states) {
          final disabled = states.contains(WidgetState.disabled);
          final hovered = states.contains(WidgetState.hovered);
          final pressed = states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.xSmall,
            children: [
              AnimatedContainer(
                duration: ledgerAnimationDuration(context),
                curve: theme.motion.themeCurve,
                alignment: Alignment.center,
                width: theme.layout.iconMedium,
                height: theme.layout.iconMedium,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.radius.small),
                  color: disabled
                      ? colors.controlDisabledBackground
                      : selected
                      ? hovered || pressed
                            ? colors.primaryContainerHover
                            : colors.controlSelected
                      : pressed
                      ? colors.controlBackgroundPressed
                      : hovered
                      ? colors.controlBackgroundHover
                      : colors.controlBackground,
                  border: Border.all(
                    color: disabled
                        ? colors.borderSubtle
                        : focused
                        ? colors.inputBorderFocus
                        : selected
                        ? colors.controlSelected
                        : hovered
                        ? colors.borderStrong
                        : colors.border,
                    width: focused
                        ? theme.layout.selectedBorderWidth
                        : theme.layout.borderWidth,
                  ),
                ),
                child: selected
                    ? Icon(
                        value == null
                            ? LedgerIcons.subtract
                            : LedgerIcons.check,
                        size: theme.layout.iconSmall,
                        color: disabled
                            ? colors.controlDisabledContent
                            : colors.controlSelectedContent,
                      )
                    : null,
              ),
              if (label case final text?)
                Flexible(
                  child: Text(
                    text,
                    style: theme.typography.labelMedium.copyWith(
                      color: disabled
                          ? colors.textDisabled
                          : colors.textPrimary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class LedgerSwitch extends StatelessWidget {
  const LedgerSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final duration = ledgerAnimationDuration(context);
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      child: LedgerInteractive(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        focusNode: focusNode,
        builder: (context, states) {
          final disabled = states.contains(WidgetState.disabled);
          final hovered = states.contains(WidgetState.hovered);
          final pressed = states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.xSmall,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: theme.motion.themeCurve,
                width: theme.spacing.xXXLarge,
                height: theme.layout.iconLarge,
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.radius.pill),
                  border: focused
                      ? Border.all(
                          color: colors.inputBorderFocus,
                          width: theme.layout.selectedBorderWidth,
                        )
                      : null,
                ),
                padding: EdgeInsets.all(theme.spacing.xXSmall),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.radius.pill),
                  color: disabled
                      ? colors.controlDisabledBackground
                      : value
                      ? pressed
                            ? colors.primaryPressed
                            : hovered
                            ? colors.primaryHover
                            : colors.primary
                      : pressed || hovered
                      ? colors.controlBackgroundPressed
                      : colors.controlBackgroundHover,
                ),
                child: AnimatedAlign(
                  duration: duration,
                  curve: theme.motion.themeCurve,
                  alignment: value
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: disabled
                          ? colors.controlDisabledContent
                          : value
                          ? colors.primaryOn
                          : colors.textPrimary,
                    ),
                    child: SizedBox.square(dimension: theme.layout.iconSmall),
                  ),
                ),
              ),
              if (label case final text?)
                Flexible(
                  child: Text(
                    text,
                    style: theme.typography.labelMedium.copyWith(
                      color: disabled
                          ? colors.textDisabled
                          : colors.textPrimary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class LedgerChip extends StatelessWidget {
  const LedgerChip({
    required this.label,
    required this.selected,
    required this.onChanged,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => _ChoiceButton(
    label: label,
    selected: selected,
    icon: icon,
    chip: true,
    onPressed: onChanged == null ? null : () => onChanged!(!selected),
  );
}

typedef LedgerChoice<T extends Object> = ({T value, String label});

class LedgerSegmentedControl<T extends Object> extends StatelessWidget {
  const LedgerSegmentedControl({
    required this.choices,
    required this.value,
    required this.onChanged,
    this.disabledValues = const {},
    this.stretch = false,
    super.key,
  });

  final List<LedgerChoice<T>> choices;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Set<T> disabledValues;
  final bool stretch;

  void _move(int direction) {
    final available = choices
        .where((item) => !disabledValues.contains(item.value))
        .toList();
    if (available.isEmpty) return;
    final index = available.indexWhere((item) => item.value == value);
    final next = index < 0
        ? (direction > 0 ? 0 : available.length - 1)
        : (index + direction) % available.length;
    onChanged?.call(available[next].value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final buttons = [
      for (final item in choices)
        _ChoiceButton(
          key: ValueKey(item.value),
          label: item.label,
          selected: value == item.value,
          onPressed: onChanged == null || disabledValues.contains(item.value)
              ? null
              : () => onChanged!(item.value),
        ),
    ];
    return CallbackShortcuts(
      bindings: {
        if (onChanged != null) ...{
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _move(-direction),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _move(direction),
        },
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.controlBackground,
          borderRadius: BorderRadius.circular(theme.radius.large),
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.xXSmall),
          child: stretch
              ? Row(
                  spacing: theme.spacing.xXSmall,
                  children: [
                    for (final button in buttons) Expanded(child: button),
                  ],
                )
              : Wrap(
                  spacing: theme.spacing.xXSmall,
                  runSpacing: theme.spacing.xXSmall,
                  children: buttons,
                ),
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.chip = false,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final bool chip;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final radius = BorderRadius.circular(
      chip ? theme.radius.xL : theme.radius.medium,
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: onPressed != null,
      child: LedgerInteractive(
        onPressed: onPressed,
        borderRadius: radius,
        builder: (context, states) {
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final hovered = states.contains(WidgetState.hovered);
          final focused = states.contains(WidgetState.focused);
          final foreground = disabled
              ? colors.controlDisabledContent
              : selected
              ? colors.controlSelectedContent
              : chip
              ? colors.textPrimary
              : colors.textSecondary;
          final labelStyle = theme.typography.labelMedium.copyWith(
            color: foreground,
          );
          return AnimatedContainer(
            duration: ledgerAnimationDuration(context),
            curve: theme.motion.themeCurve,
            constraints: BoxConstraints(
              minHeight: theme.layout.buttonSmallHeight,
              minWidth: chip ? 0 : 96,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.small,
              vertical: theme.spacing.xXSmall,
            ),
            decoration: BoxDecoration(
              color: disabled
                  ? colors.controlDisabledBackground
                  : selected
                  ? hovered || pressed
                        ? colors.primaryContainerHover
                        : colors.controlSelected
                  : pressed
                  ? colors.controlBackgroundPressed
                  : hovered
                  ? colors.controlBackgroundHover
                  : chip
                  ? colors.controlBackground
                  : Colors.transparent,
              borderRadius: radius,
              border: Border.all(
                color: disabled
                    ? colors.borderStrong
                    : focused
                    ? colors.inputBorderFocus
                    : selected
                    ? colors.primary
                    : chip
                    ? colors.border
                    : Colors.transparent,
                width: focused
                    ? theme.layout.selectedBorderWidth
                    : theme.layout.borderWidth,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: theme.spacing.xSmall,
              children: [
                if (icon case final symbol?)
                  Icon(symbol, size: theme.layout.iconSmall, color: foreground),
                Flexible(
                  child: chip
                      ? Text(
                          label,
                          textAlign: TextAlign.center,
                          style: labelStyle,
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(label, maxLines: 1, style: labelStyle),
                        ),
                ),
                if (chip && selected)
                  Icon(
                    LedgerIcons.check,
                    size: theme.layout.iconSmall,
                    color: foreground,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
