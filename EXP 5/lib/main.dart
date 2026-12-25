import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeworaExp5App());
}

/// Standalone entry point for EXP 5 (Multithreading with Dart Isolates).
class SeworaExp5App extends StatelessWidget {
  const SeworaExp5App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA - EXP 5',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.multithreading,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
