import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:material_ui/material_ui.dart';

class BootstrapScreen extends StatelessWidget {
  const BootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Scaffold(
      body: Center(
        child: Text(
          'Ledger',
          style: theme.typography.headingH1.copyWith(
            color: theme.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
