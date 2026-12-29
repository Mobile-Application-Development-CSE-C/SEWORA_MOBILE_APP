import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeworaExp7App());
}

/// Standalone entry point for EXP 7 (Alert Upon Receiving a Message).
class SeworaExp7App extends StatelessWidget {
  const SeworaExp7App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA - EXP 7 Message Alerts',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
