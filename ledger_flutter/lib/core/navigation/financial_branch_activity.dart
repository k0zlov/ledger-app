import 'package:flutter/widgets.dart';

/// Inactive branches remain mounted with tickers disabled.
class FinancialBranchActivity extends StatefulWidget {
  const FinancialBranchActivity({
    required this.onChanged,
    required this.child,
    super.key,
  });

  final ValueChanged<bool> onChanged;
  final Widget child;

  @override
  State<FinancialBranchActivity> createState() =>
      _FinancialBranchActivityState();
}

class _FinancialBranchActivityState extends State<FinancialBranchActivity> {
  bool? _active;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _active) return;
    _active = active;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _active == active) widget.onChanged(active);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
