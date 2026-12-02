import 'package:ledger/core/navigation/screen_factory.dart';
import 'package:ledger/di_container.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await registerDependencies();
  runApp(ScreenFactory.renderApplication());
}
