import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeworaExp3App());
}

/// Standalone entry point for EXP 3 (MongoDB Tailor Bookings CRUD).
class SeworaExp3App extends StatelessWidget {
  const SeworaExp3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA - EXP 3',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.bookings,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
