import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeworaExp6App());
}

/// Standalone entry point for EXP 6 (GPS Location Information).
class SeworaExp6App extends StatelessWidget {
  const SeworaExp6App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA - EXP 6 GPS Location',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
