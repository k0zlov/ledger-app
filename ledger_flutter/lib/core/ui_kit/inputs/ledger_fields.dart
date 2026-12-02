import 'dart:ui' show SemanticsValidationResult;

import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum LedgerInputSize { small, medium, large }

class LedgerTextField extends StatelessWidget {
  const LedgerTextField({
    this.controller,
    this.focusNode,
    this.size = LedgerInputSize.medium,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final LedgerInputSize size;
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;

  @override
  Widget build(BuildContext context) => _EditableField(
    controller: controller,
    focusNode: focusNode,
    size: size,
    label: label,
    placeholder: placeholder,
    helperText: helperText,
    errorText: errorText,
    isRequired: isRequired,
    leading: leading,
    trailing: trailing,
    enabled: enabled,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    onEditingComplete: onEditingComplete,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    obscureText: obscureText,
  );
}

class LedgerTextArea extends StatelessWidget {
  const LedgerTextArea({
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.onChanged,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => _EditableField(
    controller: controller,
    focusNode: focusNode,
    label: label,
    placeholder: placeholder,
    helperText: helperText,
    errorText: errorText,
    enabled: enabled,
    onChanged: onChanged,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    multiline: true,
  );
}

class LedgerAmountField extends StatelessWidget {
  const LedgerAmountField({
    this.controller,
    this.focusNode,
    this.size = LedgerInputSize.medium,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.currencyLabel,
    this.locale = 'en',
    this.enabled = true,
    this.onAmountChanged,
    this.onAmountSubmitted,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final LedgerInputSize size;
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final String? currencyLabel;
  final String locale;
  final bool enabled;
  final ValueChanged<int?>? onAmountChanged;
  final ValueChanged<int?>? onAmountSubmitted;

  @override
  Widget build(BuildContext context) => LedgerTextField(
    controller: controller,
    focusNode: focusNode,
    size: size,
    label: label,
    placeholder: placeholder,
    helperText: helperText,
    errorText: errorText,
    isRequired: isRequired,
    enabled: enabled,
    trailing: currencyLabel == null ? null : Text(currencyLabel!),
    keyboardType: const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    ),
    onChanged: onAmountChanged == null
        ? null
        : (value) =>
              onAmountChanged!(LedgerMoney.tryParse(value, locale: locale)),
    onSubmitted: onAmountSubmitted == null
        ? null
        : (value) =>
              onAmountSubmitted!(LedgerMoney.tryParse(value, locale: locale)),
  );
}

@immutable
class LedgerSelectOption<T extends Object> {
  const LedgerSelectOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
}

class LedgerSelect<T extends Object> extends StatefulWidget {
  const LedgerSelect({
    required this.options,
    required this.value,
    required this.onChanged,
    this.size = LedgerInputSize.medium,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.leading,
    this.itemBuilder,
    super.key,
  });

  final List<LedgerSelectOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final LedgerInputSize size;
  final FocusNode? focusNode;
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final Widget? leading;
  final Widget Function(BuildContext, LedgerSelectOption<T>)? itemBuilder;

  @override
  State<LedgerSelect<T>> createState() => _LedgerSelectState<T>();
}

class _LedgerSelectState<T extends Object> extends State<LedgerSelect<T>> {
  final _internalFocus = FocusNode();
  final _initialOptionFocus = FocusNode();
  bool _open = false;

  @override
  void dispose() {
    _initialOptionFocus.dispose();
    _internalFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.options
        .where((item) => item.value == widget.value)
        .firstOrNull;
    final enabled =
        widget.onChanged != null && widget.options.any((item) => item.enabled);
    final focus = widget.focusNode ?? _internalFocus;
    final focusOnOpen = LedgerFocusVisibility.of(context);
    final initialOption = selected?.enabled ?? false
        ? selected
        : widget.options.where((option) => option.enabled).firstOrNull;
    return LedgerDropdownMenu(
      focusNode: focus,
      width: context.ledgerTheme.layout.inputWidth,
      onOpen: () {
        setState(() => _open = true);
        if (focusOnOpen) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _open && focus.hasPrimaryFocus) {
              _initialOptionFocus.requestFocus();
            }
          });
        }
      },
      onClose: () {
        if (mounted) setState(() => _open = false);
      },
      items: [
        for (final option in widget.options)
          LedgerMenuItem(
            label: option.label,
            icon: option.icon,
            selected: option.value == widget.value,
            focusNode: identical(option, initialOption)
                ? _initialOptionFocus
                : null,
            onPressed: option.enabled && enabled
                ? () => widget.onChanged?.call(option.value)
                : null,
            child: widget.itemBuilder?.call(context, option),
          ),
      ],
      builder: (context, controller, _) => _PickerField(
        label: widget.label,
        helperText: widget.helperText,
        errorText: widget.errorText,
        isRequired: widget.isRequired,
        placeholder: widget.placeholder,
        value: selected?.label,
        focusNode: focus,
        size: widget.size,
        leading: widget.leading,
        icon: LedgerIcons.expand,
        open: _open,
        onPressed: enabled
            ? () => controller.isOpen ? controller.close() : controller.open()
            : null,
      ),
    );
  }
}

/// Displays a field value and opens a caller-provided picker.
class LedgerPickerButton extends StatelessWidget {
  const LedgerPickerButton({
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
    this.leading,
    this.size = LedgerInputSize.small,
    this.showLabel = true,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onPressed;
  final Widget? leading;
  final LedgerInputSize size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) => _PickerField(
    label: showLabel ? label : null,
    semanticLabel: label,
    value: value,
    icon: icon,
    onPressed: onPressed,
    leading: leading,
    size: size,
    placeholder: null,
    helperText: null,
    errorText: null,
    focusNode: null,
  );
}

class LedgerDateField extends StatelessWidget {
  const LedgerDateField({
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.size = LedgerInputSize.medium,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.formatDate,
    super.key,
  });

  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime>? onChanged;
  final LedgerInputSize size;
  final FocusNode? focusNode;
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final String Function(DateTime)? formatDate;

  Future<void> _chooseDate(BuildContext context) async {
    final first = LedgerCalendar.utcDay(firstDate);
    final last = LedgerCalendar.utcDay(lastDate);
    final current = value == null ? null : LedgerCalendar.utcDay(value!);
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: current == null
          ? null
          : current.isBefore(first)
          ? first
          : current.isAfter(last)
          ? last
          : current,
    );
    if (picked != null && context.mounted) {
      onChanged?.call(LedgerCalendar.utcDay(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = value;
    final localizations = MaterialLocalizations.of(context);
    return _PickerField(
      label: label,
      helperText: helperText,
      errorText: errorText,
      isRequired: isRequired,
      placeholder: placeholder ?? localizations.dateInputLabel,
      value: date == null
          ? null
          : (formatDate ?? localizations.formatCompactDate)(
              LedgerCalendar.utcDay(date),
            ),
      focusNode: focusNode,
      size: size,
      icon: LedgerIcons.calendar,
      onPressed: onChanged == null ? null : () => _chooseDate(context),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.helperText,
    required this.errorText,
    required this.placeholder,
    required this.value,
    required this.focusNode,
    required this.size,
    required this.icon,
    required this.onPressed,
    this.isRequired = false,
    this.leading,
    this.semanticLabel,
    this.open,
  });

  final String? label;
  final String? semanticLabel;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final String? placeholder;
  final String? value;
  final FocusNode? focusNode;
  final LedgerInputSize size;
  final IconData icon;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool? open;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final instructions = errorText ?? helperText;
    final hint = isRequired
        ? [context.l10n.requiredField, ?instructions].join(' ')
        : instructions;
    return _FieldCaption(
      label: label,
      isRequired: isRequired,
      message: errorText ?? helperText,
      hasError: errorText != null,
      enabled: onPressed != null,
      child: Semantics(
        label: semanticLabel ?? label,
        value: value ?? placeholder,
        hint: hint,
        isRequired: isRequired ? true : null,
        expanded: open,
        validationResult: errorText == null
            ? SemanticsValidationResult.none
            : SemanticsValidationResult.invalid,
        button: true,
        enabled: onPressed != null,
        child: LedgerInteractive(
          onPressed: onPressed,
          focusNode: focusNode,
          borderRadius: BorderRadius.circular(theme.radius.large),
          builder: (context, states) => _FieldBox(
            size: size,
            enabled: onPressed != null,
            hasError: errorText != null,
            focused: open == true || states.contains(WidgetState.focused),
            hovered: states.contains(WidgetState.hovered),
            leading: leading == null ? null : ExcludeSemantics(child: leading),
            trailing: ExcludeSemantics(child: Icon(icon)),
            child: ExcludeSemantics(
              child: Text(
                value ?? placeholder ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inputStyle(theme, size).copyWith(
                  color: onPressed == null
                      ? theme.colors.textDisabled
                      : value == null
                      ? theme.colors.inputPlaceholder
                      : theme.colors.inputText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditableField extends StatefulWidget {
  const _EditableField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.placeholder,
    required this.helperText,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
    required this.keyboardType,
    required this.textInputAction,
    this.isRequired = false,
    this.size = LedgerInputSize.medium,
    this.leading,
    this.trailing,
    this.onSubmitted,
    this.onEditingComplete,
    this.autofillHints,
    this.obscureText = false,
    this.multiline = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final LedgerInputSize size;
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final Iterable<String>? autofillHints;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool multiline;

  @override
  State<_EditableField> createState() => _EditableFieldState();
}

class _EditableFieldState extends State<_EditableField> {
  final _internalFocus = FocusNode();
  bool _hovered = false;

  @override
  void dispose() {
    _internalFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final focus = widget.focusNode ?? _internalFocus;
    final style = _inputStyle(theme, widget.size);
    return _FieldCaption(
      label: widget.label,
      isRequired: widget.isRequired,
      message: widget.errorText ?? widget.helperText,
      enabled: widget.enabled,
      hasError: widget.errorText != null,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: ListenableBuilder(
          listenable: focus,
          builder: (context, child) => _FieldBox(
            size: widget.size,
            enabled: widget.enabled,
            hasError: widget.errorText != null,
            focused: focus.hasFocus,
            hovered: _hovered,
            multiline: widget.multiline,
            leading: widget.leading,
            trailing: widget.trailing,
            child: child!,
          ),
          child: MergeSemantics(
            child: Semantics(
              label: widget.label ?? widget.placeholder,
              hint:
                  widget.errorText ??
                  widget.helperText ??
                  (widget.label == null ? null : widget.placeholder),
              isRequired: widget.isRequired ? true : null,
              validationResult: widget.errorText == null
                  ? SemanticsValidationResult.none
                  : SemanticsValidationResult.invalid,
              child: TextField(
                controller: widget.controller,
                focusNode: focus,
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                minLines: widget.multiline ? 4 : 1,
                maxLines: widget.multiline ? null : 1,
                obscureText: widget.obscureText,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                onEditingComplete: widget.onEditingComplete,
                autofillHints: widget.autofillHints,
                style: style.copyWith(
                  color: widget.enabled
                      ? colors.inputText
                      : colors.textDisabled,
                ),
                cursorColor: colors.inputBorderFocus,
                decoration: InputDecoration(
                  hint: switch (widget.placeholder) {
                    final text? => ExcludeSemantics(child: Text(text)),
                    null => null,
                  },
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                  hintStyle: style.copyWith(
                    color: widget.enabled
                        ? colors.inputPlaceholder
                        : colors.textDisabled,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldCaption extends StatelessWidget {
  const _FieldCaption({
    required this.label,
    required this.message,
    required this.enabled,
    required this.hasError,
    required this.isRequired,
    required this.child,
  });

  final String? label;
  final String? message;
  final bool enabled;
  final bool hasError;
  final bool isRequired;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: constraints.hasBoundedWidth
            ? constraints.maxWidth
            : theme.layout.inputWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.xSmall,
          children: [
            if (label case final text?)
              ExcludeSemantics(
                child: DefaultTextStyle(
                  style: theme.typography.labelMedium.copyWith(
                    color: enabled
                        ? theme.colors.textSecondary
                        : theme.colors.textDisabled,
                  ),
                  child: Wrap(
                    spacing: theme.spacing.xXSmall,
                    children: [
                      Text(text),
                      if (isRequired) const Text('*'),
                    ],
                  ),
                ),
              ),
            child,
            if (message case final text?)
              Semantics(
                liveRegion: hasError,
                child: Text(
                  text,
                  style: theme.typography.captionRegular.copyWith(
                    color: hasError
                        ? theme.colors.error
                        : theme.colors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.size,
    required this.enabled,
    required this.hasError,
    required this.focused,
    required this.hovered,
    required this.child,
    this.multiline = false,
    this.leading,
    this.trailing,
  });

  final LedgerInputSize size;
  final bool enabled;
  final bool hasError;
  final bool focused;
  final bool hovered;
  final bool multiline;
  final Widget? leading;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final minimumHeight = multiline
        ? theme.layout.textAreaMinHeight
        : switch (size) {
            LedgerInputSize.small => theme.layout.inputSmallHeight,
            LedgerInputSize.medium => theme.layout.inputMediumHeight,
            LedgerInputSize.large => theme.layout.inputLargeHeight,
          };
    final outline = !enabled
        ? colors.borderSubtle
        : hasError
        ? colors.inputErrorBorder
        : focused
        ? colors.inputBorderFocus
        : hovered
        ? colors.inputBorderHover
        : colors.inputBorder;
    final radius = BorderRadius.circular(theme.radius.large);
    return AnimatedContainer(
      duration: ledgerAnimationDuration(context),
      curve: theme.motion.themeCurve,
      constraints: BoxConstraints(minHeight: minimumHeight),
      alignment: multiline
          ? AlignmentDirectional.topStart
          : AlignmentDirectional.centerStart,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: multiline ? theme.spacing.medium : theme.spacing.xSmall,
      ),
      decoration: BoxDecoration(
        color: !enabled
            ? colors.controlDisabledBackground
            : hovered && !focused
            ? colors.inputBackgroundHover
            : colors.inputBackground,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: outline,
          width: enabled && focused && !hasError
              ? theme.layout.selectedBorderWidth
              : theme.layout.borderWidth,
        ),
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          size: theme.layout.iconLarge,
          color: enabled ? colors.iconPrimary : colors.iconDisabled,
        ),
        child: DefaultTextStyle(
          style: _inputStyle(theme, size).copyWith(
            color: enabled ? colors.textSecondary : colors.textDisabled,
          ),
          child: Row(
            spacing: theme.spacing.xSmall,
            children: [
              ?leading,
              Expanded(child: child),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

TextStyle _inputStyle(LedgerTheme theme, LedgerInputSize size) =>
    size == LedgerInputSize.large
    ? theme.typography.bodyRegular
    : theme.typography.bodySmall;
