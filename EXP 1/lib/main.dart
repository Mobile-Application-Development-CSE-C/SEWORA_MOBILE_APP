import 'package:material_ui/material_ui.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/sewora_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeworaApp());
}

/// Root widget for the SEWORA Smart Tailor Booking & Workload Management System.
class SeworaApp extends StatelessWidget {
  const SeworaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SEWORA',
      debugShowCheckedModeBanner: false,
      theme: SeworaTheme.lightTheme,
      initialRoute: AppRoutes.landing,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
