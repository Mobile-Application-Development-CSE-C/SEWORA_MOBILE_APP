import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeworaExp2App());
}

/// Standalone entry point for EXP 2 (Layout Managers & Event Listeners).
class SeworaExp2App extends StatelessWidget {
  const SeworaExp2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA - EXP 2',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.customerDashboard,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
